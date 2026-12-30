package com.taolife.aicore.client;

import com.taolife.aicore.config.ChatConfigVO;
import com.taolife.aicore.config.EmbeddingConfigVO;
import org.springframework.ai.openai.OpenAiChatModel;
import org.springframework.ai.openai.OpenAiChatOptions;
import org.springframework.ai.openai.OpenAiEmbeddingModel;
import org.springframework.ai.openai.OpenAiEmbeddingOptions;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.time.Duration;

/**
 * Spring AI 模型工厂
 * 根据数据库中的动态配置（地址、密钥、模型、超时等）编程式构建 ChatModel / EmbeddingModel
 *
 * @author 文二
 */
@Component
public class SpringAiModelFactory {

    private static final int DEFAULT_CHAT_TIMEOUT_MS = 120_000;
    private static final int DEFAULT_EMBEDDING_TIMEOUT_MS = 30_000;
    private static final int DEFAULT_MAX_RETRIES = 2;

    /**
     * 构建聊天模型
     *
     * @param config 聊天配置
     * @return Spring AI 聊天模型
     */
    public OpenAiChatModel createChatModel(ChatConfigVO config) {
        OpenAiChatOptions.Builder builder = OpenAiChatOptions.builder();
        builder.baseUrl(resolveBaseUrl(config.getFullUrl(), "/chat/completions"));
        builder.apiKey(config.getEncryptedApiKey());
        builder.model(config.getModel());
        if (config.getTemperature() != null) {
            builder.temperature(config.getTemperature());
        }
        if (config.getMaxTokens() != null) {
            builder.maxTokens(config.getMaxTokens());
        }
        if (config.getTopP() != null) {
            builder.topP(config.getTopP());
        }
        builder.timeout(Duration.ofMillis(resolveTimeout(config.getTimeoutMs(), DEFAULT_CHAT_TIMEOUT_MS)));
        builder.maxRetries(resolveRetries(config.getMaxRetries()));
        return OpenAiChatModel.builder().options(builder.build()).build();
    }

    /**
     * 构建向量模型
     *
     * @param config 向量配置
     * @return Spring AI 向量模型
     */
    public OpenAiEmbeddingModel createEmbeddingModel(EmbeddingConfigVO config) {
        OpenAiEmbeddingOptions.Builder builder = OpenAiEmbeddingOptions.builder();
        builder.baseUrl(resolveBaseUrl(config.getFullUrl(), "/embeddings"));
        builder.apiKey(config.getEncryptedApiKey());
        builder.model(config.getModel());
        builder.encodingFormat(OpenAiEmbeddingOptions.EncodingFormat.FLOAT);
        if (config.getDimensions() != null && config.getDimensions() > 0) {
            builder.dimensions(config.getDimensions());
        }
        builder.timeout(Duration.ofMillis(resolveTimeout(config.getTimeoutMs(), DEFAULT_EMBEDDING_TIMEOUT_MS)));
        builder.maxRetries(resolveRetries(config.getMaxRetries()));
        return OpenAiEmbeddingModel.builder().options(builder.build()).build();
    }

    /**
     * 从完整接口地址推导 OpenAI SDK 需要的 baseUrl
     * 例如 https://api.deepseek.com/chat/completions -> https://api.deepseek.com
     *
     * @param fullUrl        完整接口地址
     * @param endpointSuffix 接口后缀（如 /chat/completions、/embeddings）
     * @return baseUrl
     */
    public static String resolveBaseUrl(String fullUrl, String endpointSuffix) {
        if (!StringUtils.hasText(fullUrl)) {
            return fullUrl;
        }
        String url = fullUrl.replaceAll("/+$", "");
        if (endpointSuffix != null && url.endsWith(endpointSuffix)) {
            url = url.substring(0, url.length() - endpointSuffix.length());
        }
        return url.replaceAll("/+$", "");
    }

    /**
     * 解析超时时间（毫秒）
     *
     * @param timeoutMs    配置值
     * @param defaultValue 默认值
     * @return 有效超时时间
     */
    public static int resolveTimeout(Integer timeoutMs, int defaultValue) {
        return timeoutMs != null && timeoutMs > 0 ? timeoutMs : defaultValue;
    }

    /**
     * 解析最大重试次数
     *
     * @param retries 配置值
     * @return 有效重试次数
     */
    public static int resolveRetries(Integer retries) {
        return retries != null && retries >= 0 ? retries : DEFAULT_MAX_RETRIES;
    }
}
