package com.taolife.aichat.service.impl;

import com.taolife.aichat.service.IAiConfigService;
import com.taolife.aichat.service.IAnswerGenerationService;
import com.taolife.aichat.service.IContextBuilderService;
import com.taolife.aichat.service.IModelConcurrencyService;
import com.taolife.aicore.client.AiClient;
import com.taolife.aicore.config.ChatConfigVO;
import com.taolife.aicore.model.StreamChunk;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import reactor.core.publisher.Flux;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * AI 回答生成服务单元测试
 * 验证流式生成期间正确占用并释放模型并发槽位
 */
class AnswerGenerationServiceImplTest {

    private AiClient aiClient;
    private IAiConfigService aiConfigService;
    private IModelConcurrencyService modelConcurrencyService;
    private AnswerGenerationServiceImpl service;
    private ChatConfigVO config;

    @BeforeEach
    void setUp() {
        aiClient = mock(AiClient.class);
        aiConfigService = mock(IAiConfigService.class);
        modelConcurrencyService = mock(IModelConcurrencyService.class);
        service = new AnswerGenerationServiceImpl(aiClient, aiConfigService, modelConcurrencyService);

        config = new ChatConfigVO();
        config.setModelId("model-1");
        config.setModel("test-model");
        config.setTemperature(0.7);
        config.setMaxTokens(1024);
        when(aiConfigService.getChatConfig()).thenReturn(config);
    }

    @Test
    void shouldAcquireAndReleaseConcurrencySlotOnCompletion() {
        when(aiClient.chatCompletionsStream(any(), eq(config)))
                .thenReturn(Flux.just(StreamChunk.answer("你好")));

        List<String> chunks = new ArrayList<>();
        List<Boolean> doneFlags = new ArrayList<>();
        IAnswerGenerationService.StreamCallback callback = new IAnswerGenerationService.StreamCallback() {
            @Override
            public void onChunk(String content, boolean done) {
                chunks.add(content);
                doneFlags.add(done);
            }
        };

        service.generateAnswerStream("session-1", "问题", new IContextBuilderService.PromptContext(), false, callback);

        verify(modelConcurrencyService, times(1)).acquire("model-1");
        verify(modelConcurrencyService, times(1)).release("model-1");
        assertTrue(chunks.contains("你好"));
        assertTrue(doneFlags.contains(true));
    }

    @Test
    void shouldReleaseConcurrencySlotOnError() {
        when(aiClient.chatCompletionsStream(any(), eq(config)))
                .thenReturn(Flux.error(new RuntimeException("llm down")));

        List<Boolean> doneFlags = new ArrayList<>();
        IAnswerGenerationService.StreamCallback callback = new IAnswerGenerationService.StreamCallback() {
            @Override
            public void onChunk(String content, boolean done) {
                doneFlags.add(done);
            }
        };

        service.generateAnswerStream("session-1", "问题", new IContextBuilderService.PromptContext(), false, callback);

        verify(modelConcurrencyService, times(1)).acquire("model-1");
        verify(modelConcurrencyService, times(1)).release("model-1");
        assertTrue(doneFlags.contains(true));
    }
}
