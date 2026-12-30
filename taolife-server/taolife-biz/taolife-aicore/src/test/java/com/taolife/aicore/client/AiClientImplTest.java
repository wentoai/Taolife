package com.taolife.aicore.client;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.taolife.aicore.config.ChatConfigVO;
import com.taolife.aicore.config.EmbeddingConfigVO;
import com.taolife.aicore.exception.LlmException;
import com.taolife.aicore.model.ChatCompletionRequest;
import com.taolife.aicore.model.ChatCompletionResponse;
import com.taolife.aicore.model.Message;
import com.taolife.aicore.model.StreamChunk;
import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
import java.util.List;
import java.util.function.Supplier;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.ai.chat.messages.AssistantMessage;
import org.springframework.ai.chat.messages.part.ReasoningPart;
import org.springframework.ai.chat.metadata.ChatGenerationMetadata;
import org.springframework.ai.chat.metadata.ChatResponseMetadata;
import org.springframework.ai.chat.metadata.DefaultUsage;
import org.springframework.ai.chat.model.ChatResponse;
import org.springframework.ai.chat.model.Generation;
import org.springframework.ai.chat.prompt.Prompt;
import org.springframework.ai.openai.OpenAiChatModel;
import org.springframework.ai.openai.OpenAiChatOptions;
import org.springframework.ai.openai.OpenAiEmbeddingModel;
import reactor.core.publisher.Flux;

/** 基于 Spring AI 的 LLM 客户端单元测试 覆盖非流式响应映射、流式思考/回答块拆分、错误转换与向量化调用 */
class AiClientImplTest {

    private SpringAiModelFactory modelFactory;
    private MeterRegistry meterRegistry;
    private OpenAiChatModel chatModel;
    private OpenAiEmbeddingModel embeddingModel;
    private AiClientImpl aiClient;
    private ChatConfigVO chatConfig;

    @BeforeEach
    void setUp() {
        modelFactory = mock(SpringAiModelFactory.class);
        meterRegistry = mock(MeterRegistry.class);
        chatModel = mock(OpenAiChatModel.class);
        embeddingModel = mock(OpenAiEmbeddingModel.class);

        Timer timer = mock(Timer.class);
        when(meterRegistry.timer(anyString(), any(String[].class))).thenReturn(timer);
        when(meterRegistry.counter(anyString(), any(String[].class))).thenReturn(mock(Counter.class));
        when(timer.record(any(Supplier.class)))
                .thenAnswer(invocation -> ((Supplier<?>) invocation.getArgument(0)).get());

        when(modelFactory.createChatModel(any(ChatConfigVO.class))).thenReturn(chatModel);
        when(modelFactory.createEmbeddingModel(any(EmbeddingConfigVO.class))).thenReturn(embeddingModel);

        chatConfig = new ChatConfigVO();
        chatConfig.setFullUrl("https://api.deepseek.com/chat/completions");
        chatConfig.setModel("deepseek-v4");
        chatConfig.setEncryptedApiKey("sk-test");
        chatConfig.setTemperature(0.2);
        chatConfig.setMaxTokens(5000);
        chatConfig.setVendorCode("deepseek");
        chatConfig.setModelId("model-1");

        aiClient = new AiClientImpl(modelFactory, meterRegistry);
    }

    private ChatResponse buildResponse(String reasoning, String content) {
        AssistantMessage.Builder<?> builder = AssistantMessage.builder();
        if (reasoning != null) {
            builder.reasoning(ReasoningPart.of(reasoning));
        }
        builder.content(content);
        AssistantMessage message = builder.build();
        Generation generation = new Generation(
                message, ChatGenerationMetadata.builder().finishReason("stop").build());
        ChatResponseMetadata metadata = ChatResponseMetadata.builder()
                .id("resp-1")
                .model("deepseek-v4")
                .usage(new DefaultUsage(10, 20, 30))
                .build();
        return new ChatResponse(List.of(generation), metadata);
    }

    @Test
    void shouldMapNonStreamResponseAndInjectThinkingParam() {
        when(chatModel.call(any(Prompt.class))).thenReturn(buildResponse(null, "答案内容"));

        ChatCompletionRequest request = ChatCompletionRequest.builder()
                .model("deepseek-v4")
                .messages(List.of(Message.system("你是助手"), Message.user("你好")))
                .enableThinking(true)
                .build();

        ChatCompletionResponse response = aiClient.chatCompletions(request, chatConfig);

        assertEquals("resp-1", response.getId());
        assertEquals("deepseek-v4", response.getModel());
        assertEquals("答案内容", response.getChoices().get(0).getMessage().getContent());
        assertEquals(30, response.getUsage().getTotalTokens());

        ArgumentCaptor<Prompt> promptCaptor = ArgumentCaptor.forClass(Prompt.class);
        verify(chatModel).call(promptCaptor.capture());
        OpenAiChatOptions options = (OpenAiChatOptions) promptCaptor.getValue().getOptions();
        assertNotNull(options);
        assertNotNull(options.getExtraBody());
        assertEquals("enabled", ((java.util.Map<?, ?>) options.getExtraBody().get("thinking")).get("type"));
    }

    @Test
    void shouldSplitReasoningAndAnswerChunks() {
        when(chatModel.stream(any(Prompt.class))).thenReturn(Flux.just(buildResponse("先思考", "正式回答")));

        ChatCompletionRequest request = ChatCompletionRequest.builder()
                .model("deepseek-v4")
                .messages(List.of(Message.user("你好")))
                .enableThinking(true)
                .build();

        List<StreamChunk> chunks = aiClient.chatCompletionsStream(request, chatConfig)
                .collectList()
                .block();

        assertNotNull(chunks);
        assertEquals(2, chunks.size());
        assertEquals(StreamChunk.ChunkType.THINKING, chunks.get(0).type());
        assertEquals("先思考", chunks.get(0).content());
        assertEquals(StreamChunk.ChunkType.ANSWER, chunks.get(1).type());
        assertEquals("正式回答", chunks.get(1).content());
    }

    @Test
    void shouldFilterThinkingChunksWhenThinkingDisabled() {
        when(chatModel.stream(any(Prompt.class))).thenReturn(Flux.just(buildResponse("内部思考", "正式回答")));

        ChatCompletionRequest request = ChatCompletionRequest.builder()
                .model("deepseek-v4")
                .messages(List.of(Message.user("你好")))
                .enableThinking(false)
                .build();

        List<StreamChunk> chunks = aiClient.chatCompletionsStream(request, chatConfig)
                .collectList()
                .block();

        assertNotNull(chunks);
        assertEquals(1, chunks.size());
        assertEquals("正式回答", chunks.get(0).content());
    }

    @Test
    void shouldWrapErrorsAsLlmException() {
        when(chatModel.call(any(Prompt.class))).thenThrow(new RuntimeException("upstream down"));
        ChatCompletionRequest request = ChatCompletionRequest.builder()
                .model("deepseek-v4")
                .messages(List.of(Message.user("你好")))
                .build();

        LlmException ex = assertThrows(LlmException.class, () -> aiClient.chatCompletions(request, chatConfig));
        assertEquals("LLM_CALL_FAILED", ex.getErrorCode());
        assertTrue(ex.getMessage().contains("upstream down"));
    }

    @Test
    void shouldDelegateEmbeddingToSpringAiModel() {
        when(embeddingModel.embed("hello")).thenReturn(new float[] {1f, 2f, 3f});
        EmbeddingConfigVO embeddingConfig = new EmbeddingConfigVO();
        embeddingConfig.setFullUrl("https://api.moark.com/v1/embeddings");
        embeddingConfig.setModel("Qwen3-Embedding-8B");
        embeddingConfig.setEncryptedApiKey("sk-test");
        embeddingConfig.setDimensions(1024);

        float[] vector = aiClient.embed("hello", embeddingConfig);

        assertEquals(3, vector.length);
        verify(embeddingModel).embed("hello");
    }

    @Test
    void shouldResolveBaseUrlFromFullEndpointUrl() {
        assertEquals(
                "https://api.deepseek.com",
                SpringAiModelFactory.resolveBaseUrl("https://api.deepseek.com/chat/completions", "/chat/completions"));
        assertEquals(
                "https://open.bigmodel.cn/api/paas/v4",
                SpringAiModelFactory.resolveBaseUrl(
                        "https://open.bigmodel.cn/api/paas/v4/chat/completions", "/chat/completions"));
        assertEquals(
                "https://api.moark.com/v1",
                SpringAiModelFactory.resolveBaseUrl("https://api.moark.com/v1/embeddings", "/embeddings"));
    }
}
