package com.taolife.aicore.client;

import com.openai.errors.OpenAIIoException;
import com.openai.errors.OpenAIRetryableException;
import com.openai.errors.OpenAIServiceException;
import com.taolife.aicore.config.ChatConfigVO;
import com.taolife.aicore.config.EmbeddingConfigVO;
import com.taolife.aicore.exception.LlmException;
import com.taolife.aicore.model.ChatCompletionRequest;
import com.taolife.aicore.model.ChatCompletionResponse;
import com.taolife.aicore.model.Message;
import com.taolife.aicore.model.StreamChunk;
import io.micrometer.core.instrument.MeterRegistry;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.ai.chat.messages.AssistantMessage;
import org.springframework.ai.chat.messages.SystemMessage;
import org.springframework.ai.chat.messages.UserMessage;
import org.springframework.ai.chat.messages.part.ReasoningPart;
import org.springframework.ai.chat.model.ChatResponse;
import org.springframework.ai.chat.model.Generation;
import org.springframework.ai.chat.prompt.Prompt;
import org.springframework.ai.openai.OpenAiChatModel;
import org.springframework.ai.openai.OpenAiChatOptions;
import org.springframework.ai.openai.OpenAiEmbeddingModel;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import reactor.core.publisher.Flux;

/**
 * 统一LLM客户端实现（基于 Spring AI + OpenAI 官方 Java SDK） 保留业务层的数据库驱动动态配置、多厂商路由与并发控制，协议适配统一交由 Spring AI 处理
 *
 * @author 文二
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AiClientImpl implements AiClient {

    private static final int MAX_CACHED_MODELS = 32;
    private static final int DEFAULT_CHAT_TIMEOUT_MS = 120_000;

    private final SpringAiModelFactory modelFactory;
    private final MeterRegistry meterRegistry;

    /** 按配置签名缓存的 ChatModel（底层复用 OpenAIClient/连接池） */
    private final Map<String, OpenAiChatModel> chatModelCache =
            Collections.synchronizedMap(new LinkedHashMap<>(16, 0.75f, true) {
                @Override
                protected boolean removeEldestEntry(Map.Entry<String, OpenAiChatModel> eldest) {
                    return size() > MAX_CACHED_MODELS;
                }
            });

    /** 按配置签名缓存的 EmbeddingModel */
    private final Map<String, OpenAiEmbeddingModel> embeddingModelCache =
            Collections.synchronizedMap(new LinkedHashMap<>(16, 0.75f, true) {
                @Override
                protected boolean removeEldestEntry(Map.Entry<String, OpenAiEmbeddingModel> eldest) {
                    return size() > MAX_CACHED_MODELS;
                }
            });

    /**
     * 非流式调用LLM API
     *
     * @param request 聊天补全请求
     * @param config 调用配置（含厂商、模型、密钥等）
     * @return 聊天补全响应
     */
    @Override
    public ChatCompletionResponse chatCompletions(ChatCompletionRequest request, ChatConfigVO config) {
        String vendor = String.valueOf(config.getVendorCode());
        String modelName = String.valueOf(config.getModel());
        log.info(
                "非流式调用LLM API，厂商: {}, 模型: {}, 消息数: {}",
                vendor,
                modelName,
                request.getMessages() != null ? request.getMessages().size() : 0);
        try {
            OpenAiChatModel model = getOrCreateChatModel(config);
            Prompt prompt = buildPrompt(request, config);

            ChatResponse response = meterRegistry
                    .timer("biz.ai.request", "vendor", vendor, "model", modelName)
                    .record(() -> model.call(prompt));

            meterRegistry
                    .counter("biz.ai.request", "vendor", vendor, "model", modelName, "status", "success")
                    .increment();
            ChatCompletionResponse result = toChatCompletionResponse(response);
            log.info(
                    "LLM API调用成功（非流式），模型: {}, Token: {}",
                    result.getModel(),
                    result.getUsage() != null && result.getUsage().getTotalTokens() != null
                            ? result.getUsage().getTotalTokens()
                            : 0);
            return result;
        } catch (Exception e) {
            meterRegistry
                    .counter("biz.ai.request", "vendor", vendor, "model", modelName, "status", "error")
                    .increment();
            log.warn("调用LLM API失败: vendor={}, model={}, error={}", vendor, modelName, e.getMessage());
            throw toLlmException(e);
        }
    }

    /**
     * 流式调用LLM API 通过 Spring AI 的流式响应自动区分思考内容（ReasoningPart）与正式回答
     *
     * @param request 聊天补全请求
     * @param config 调用配置
     * @return 标准化流式块（THINKING/ANSWER）
     */
    @Override
    public Flux<StreamChunk> chatCompletionsStream(ChatCompletionRequest request, ChatConfigVO config) {
        log.info(
                "流式调用LLM API，厂商: {}, 模型: {}, 思考模式: {}",
                config.getVendorCode(),
                config.getModel(),
                request.getEnableThinking());
        return Flux.defer(() -> {
            try {
                OpenAiChatModel model = getOrCreateChatModel(config);
                Prompt prompt = buildPrompt(request, config);
                boolean enableThinking = Boolean.TRUE.equals(request.getEnableThinking());

                return model.stream(prompt)
                        .concatMapIterable(this::toStreamChunks)
                        .filter(chunk -> enableThinking || chunk.type() != StreamChunk.ChunkType.THINKING)
                        .onErrorMap(this::toLlmException)
                        .doOnComplete(
                                () -> log.info("LLM流式调用完成: 厂商: {}, 模型: {}", config.getVendorCode(), config.getModel()));
            } catch (Exception e) {
                log.warn(
                        "流式调用LLM API失败: vendor={}, model={}, error={}",
                        config.getVendorCode(),
                        config.getModel(),
                        e.getMessage());
                return Flux.error(toLlmException(e));
            }
        });
    }

    /**
     * 文本向量化
     *
     * @param input 输入文本
     * @param config Embedding配置
     * @return 嵌入向量
     */
    @Override
    public float[] embed(String input, EmbeddingConfigVO config) {
        try {
            OpenAiEmbeddingModel model = getOrCreateEmbeddingModel(config);
            return model.embed(input);
        } catch (Exception e) {
            log.warn("调用Embedding API失败: model={}, error={}", config.getModel(), e.getMessage());
            throw toLlmException(e);
        }
    }

    /**
     * 获取或创建聊天模型（带容量上限的 LRU 缓存）
     *
     * @param config 聊天配置
     * @return Spring AI 聊天模型
     */
    private OpenAiChatModel getOrCreateChatModel(ChatConfigVO config) {
        String key = chatCacheKey(config);
        return chatModelCache.computeIfAbsent(key, k -> modelFactory.createChatModel(config));
    }

    /**
     * 获取或创建向量模型（带容量上限的 LRU 缓存）
     *
     * @param config 向量配置
     * @return Spring AI 向量模型
     */
    private OpenAiEmbeddingModel getOrCreateEmbeddingModel(EmbeddingConfigVO config) {
        String key = config.getFullUrl() + "|" + Objects.hashCode(config.getEncryptedApiKey())
                + "|" + config.getModel() + "|" + config.getDimensions()
                + "|" + config.getTimeoutMs() + "|" + config.getMaxRetries();
        return embeddingModelCache.computeIfAbsent(key, k -> modelFactory.createEmbeddingModel(config));
    }

    /**
     * 构建聊天模型缓存键
     *
     * @param config 聊天配置
     * @return 缓存键
     */
    private String chatCacheKey(ChatConfigVO config) {
        return config.getFullUrl() + "|" + Objects.hashCode(config.getEncryptedApiKey())
                + "|" + config.getModel() + "|" + config.getTimeoutMs()
                + "|" + config.getMaxRetries() + "|" + config.getVendorCode();
    }

    /**
     * 构建 Spring AI 请求（包含消息与本次请求的完整选项）
     *
     * @param request 请求参数
     * @param config 模型配置
     * @return Prompt
     */
    private Prompt buildPrompt(ChatCompletionRequest request, ChatConfigVO config) {
        List<org.springframework.ai.chat.messages.Message> messages = convertMessages(request.getMessages());

        OpenAiChatOptions.Builder builder = OpenAiChatOptions.builder();
        builder.baseUrl(SpringAiModelFactory.resolveBaseUrl(config.getFullUrl(), "/chat/completions"));
        builder.apiKey(config.getEncryptedApiKey());
        builder.model(StringUtils.hasText(request.getModel()) ? request.getModel() : config.getModel());
        Double temperature = request.getTemperature() != null ? request.getTemperature() : config.getTemperature();
        if (temperature != null) {
            builder.temperature(temperature);
        }
        Integer maxTokens = request.getMaxTokens() != null ? request.getMaxTokens() : config.getMaxTokens();
        if (maxTokens != null) {
            builder.maxTokens(maxTokens);
        }
        Double topP = request.getTopP() != null ? request.getTopP() : config.getTopP();
        if (topP != null) {
            builder.topP(topP);
        }
        builder.timeout(
                Duration.ofMillis(SpringAiModelFactory.resolveTimeout(config.getTimeoutMs(), DEFAULT_CHAT_TIMEOUT_MS)));
        builder.maxRetries(SpringAiModelFactory.resolveRetries(config.getMaxRetries()));

        // 厂商扩展参数与思考模式开关
        Map<String, Object> extraBody = new HashMap<>();
        if (request.getVendorParams() != null) {
            extraBody.putAll(request.getVendorParams());
        }
        String vendor = config.getVendorCode();
        if ("deepseek".equalsIgnoreCase(vendor) || "zhipu".equalsIgnoreCase(vendor)) {
            String thinkingType = Boolean.TRUE.equals(request.getEnableThinking()) ? "enabled" : "disabled";
            extraBody.put("thinking", Map.of("type", thinkingType));
        }
        if (!extraBody.isEmpty()) {
            builder.extraBody(extraBody);
        }

        // JSON 输出格式
        if (Boolean.TRUE.equals(request.getJsonObjectResponse())) {
            builder.responseFormat(OpenAiChatModel.ResponseFormat.builder()
                    .type(OpenAiChatModel.ResponseFormat.Type.JSON_OBJECT)
                    .build());
        }

        return new Prompt(messages, builder.build());
    }

    /**
     * 转换消息列表为 Spring AI 消息
     *
     * @param messages 原始消息列表
     * @return Spring AI 消息列表
     */
    private List<org.springframework.ai.chat.messages.Message> convertMessages(List<Message> messages) {
        List<org.springframework.ai.chat.messages.Message> result = new ArrayList<>();
        if (messages == null || messages.isEmpty()) {
            return result;
        }
        for (Message msg : messages) {
            if (msg == null) {
                continue;
            }
            String role = msg.getRole() != null ? msg.getRole().toLowerCase() : "user";
            String content = msg.getContent() != null ? msg.getContent() : "";
            switch (role) {
                case "system" -> result.add(new SystemMessage(content));
                case "assistant" -> result.add(new AssistantMessage(content));
                default -> result.add(new UserMessage(content));
            }
        }
        return result;
    }

    /**
     * 将 Spring AI 非流式响应转换为业务层响应模型
     *
     * @param response Spring AI 响应
     * @return 业务层响应
     */
    private ChatCompletionResponse toChatCompletionResponse(ChatResponse response) {
        ChatCompletionResponse result = new ChatCompletionResponse();
        if (response == null) {
            return result;
        }
        if (response.getMetadata() != null) {
            result.setId(response.getMetadata().getId());
            result.setModel(response.getMetadata().getModel());
            org.springframework.ai.chat.metadata.Usage usage =
                    response.getMetadata().getUsage();
            if (usage != null) {
                result.setUsage(ChatCompletionResponse.Usage.builder()
                        .promptTokens(usage.getPromptTokens())
                        .completionTokens(usage.getCompletionTokens())
                        .totalTokens(usage.getTotalTokens())
                        .build());
            }
        }
        List<ChatCompletionResponse.Choice> choices = new ArrayList<>();
        if (response.getResults() != null) {
            int index = 0;
            for (Generation generation : response.getResults()) {
                AssistantMessage output = generation.getOutput();
                String content = output != null ? output.getText() : null;
                String finishReason = generation.getMetadata() != null
                        ? generation.getMetadata().getFinishReason()
                        : null;
                choices.add(ChatCompletionResponse.Choice.builder()
                        .index(index++)
                        .message(content != null ? Message.assistant(content) : null)
                        .finishReason(finishReason)
                        .build());
            }
        }
        result.setChoices(choices);
        return result;
    }

    /**
     * 将 Spring AI 流式响应块拆分为思考块与回答块
     *
     * @param response Spring AI 流式响应
     * @return 标准化流式块列表
     */
    private List<StreamChunk> toStreamChunks(ChatResponse response) {
        List<StreamChunk> chunks = new ArrayList<>();
        if (response == null || response.getResult() == null) {
            return chunks;
        }
        AssistantMessage output = response.getResult().getOutput();
        if (output == null) {
            return chunks;
        }
        if (output.getReasoning() != null) {
            for (ReasoningPart part : output.getReasoning()) {
                if (part != null && StringUtils.hasText(part.text())) {
                    chunks.add(StreamChunk.thinking(part.text()));
                }
            }
        }
        if (StringUtils.hasText(output.getText())) {
            chunks.add(StreamChunk.answer(output.getText()));
        }
        return chunks;
    }

    /**
     * 将底层异常转换为统一 LLM 异常
     *
     * @param e 原始异常
     * @return 统一异常
     */
    private LlmException toLlmException(Throwable e) {
        if (e instanceof LlmException llmException) {
            return llmException;
        }
        int status = 500;
        String code = "LLM_CALL_FAILED";
        if (e instanceof OpenAIServiceException serviceException) {
            status = serviceException.statusCode();
            code = "LLM_HTTP_" + status;
        } else if (e instanceof OpenAIRetryableException) {
            status = 503;
            code = "LLM_RATE_LIMITED";
        } else if (e instanceof OpenAIIoException) {
            status = 504;
            code = "LLM_TIMEOUT";
        }
        return new LlmException(code, "调用LLM API失败: " + e.getMessage(), status, e);
    }
}
