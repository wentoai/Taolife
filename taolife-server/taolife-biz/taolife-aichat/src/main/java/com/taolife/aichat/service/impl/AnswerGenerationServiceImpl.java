package com.taolife.aichat.service.impl;

import com.taolife.aichat.service.IAiConfigService;
import com.taolife.aichat.service.IAnswerGenerationService;
import com.taolife.aichat.service.IContextBuilderService.PromptContext;
import com.taolife.aichat.service.IModelConcurrencyService;
import com.taolife.aicore.client.AiClient;
import com.taolife.aicore.config.ChatConfigVO;
import com.taolife.aicore.model.ChatCompletionRequest;
import com.taolife.aicore.model.Message;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicBoolean;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

/**
 * AI 回答生成服务实现 基于 AiClient 流式调用大模型生成回答，支持思考模式和普通模式
 *
 * @author 文二
 * @date 2026-04-18
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AnswerGenerationServiceImpl implements IAnswerGenerationService {

    private final AiClient aiClient;
    private final IAiConfigService aiConfigService;
    private final IModelConcurrencyService modelConcurrencyService;

    /**
     * 流式生成AI回答 通过AiClient流式调用大模型，将结果分块通过回调返回
     *
     * @param sessionId 会话ID
     * @param query 用户问题
     * @param context 上下文
     * @param enableThinking 是否启用思考模式
     * @param streamCallback 流式回调
     */
    @Override
    public void generateAnswerStream(
            String sessionId,
            String query,
            PromptContext context,
            boolean enableThinking,
            StreamCallback streamCallback) {
        String systemPrompt = context.getFullPrompt();
        String userPrompt = "用户问题：" + query;

        ChatConfigVO config = aiConfigService.getChatConfig();

        List<Message> messages = new ArrayList<>();
        messages.add(Message.system(systemPrompt));
        messages.add(Message.user(userPrompt));

        ChatCompletionRequest request = ChatCompletionRequest.builder()
                .model(config.getModel())
                .messages(messages)
                .temperature(config.getTemperature())
                .maxTokens(config.getMaxTokens())
                .enableThinking(enableThinking)
                .build();

        // 占用模型并发槽位，使模型选择器感知真实并发负载；确保任何结束路径只释放一次
        String modelId = config.getModelId();
        if (modelId != null && !modelId.isEmpty()) {
            modelConcurrencyService.acquire(modelId);
        }
        AtomicBoolean released = new AtomicBoolean(false);
        Runnable releaseSlot = () -> {
            if (modelId != null && !modelId.isEmpty() && released.compareAndSet(false, true)) {
                modelConcurrencyService.release(modelId);
            }
        };

        try {
            aiClient.chatCompletionsStream(request, config)
                    .subscribe(
                            chunk -> {
                                if (chunk == null || chunk.isEmpty()) {
                                    return;
                                }
                                switch (chunk.type()) {
                                    case THINKING -> streamCallback.onThinkingChunk(chunk.content(), false);
                                    case ANSWER -> streamCallback.onChunk(chunk.content(), false);
                                    case EMPTY -> {}
                                    default -> {}
                                }
                            },
                            error -> {
                                log.error("流式生成回答失败", error);
                                try {
                                    streamCallback.onChunk("生成回答时出现错误。", true);
                                } finally {
                                    releaseSlot.run();
                                }
                            },
                            () -> {
                                try {
                                    streamCallback.onThinkingChunk("", true);
                                    streamCallback.onChunk("", true);
                                } finally {
                                    releaseSlot.run();
                                }
                            });
        } catch (Exception e) {
            log.error("流式生成回答失败", e);
            try {
                streamCallback.onChunk("生成回答时出现错误。", true);
            } finally {
                releaseSlot.run();
            }
        }
    }
}
