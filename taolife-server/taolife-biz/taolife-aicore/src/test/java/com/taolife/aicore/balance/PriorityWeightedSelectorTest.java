package com.taolife.aicore.balance;

import com.taolife.aicore.config.ChatConfigVO;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

/**
 * 模型选择器单元测试
 */
class PriorityWeightedSelectorTest {

    private final PriorityWeightedSelector selector = new PriorityWeightedSelector();

    private ModelCandidate candidate(String id, int priority, int weight, int maxConcurrency, int currentConcurrency) {
        ChatConfigVO config = new ChatConfigVO();
        config.setModelId(id);
        return new ModelCandidate(id, config, priority, weight, maxConcurrency, currentConcurrency);
    }

    @Test
    void shouldSelectHigherPriorityAvailableCandidate() {
        ModelCandidate high = candidate("high", 10, 100, 5, 0);
        ModelCandidate low = candidate("low", 1, 100, 5, 0);

        ModelCandidate selected = selector.select(List.of(low, high));

        assertEquals("high", selected.modelId());
    }

    @Test
    void shouldFallbackToLowerPriorityWhenHigherGroupFull() {
        ModelCandidate high = candidate("high", 10, 100, 5, 5);
        ModelCandidate low = candidate("low", 1, 100, 5, 0);

        ModelCandidate selected = selector.select(List.of(high, low));

        assertEquals("low", selected.modelId());
    }

    @Test
    void shouldReturnNullWhenAllCandidatesFull() {
        ModelCandidate a = candidate("a", 10, 100, 2, 2);
        ModelCandidate b = candidate("b", 1, 100, 2, 2);

        assertNull(selector.select(List.of(a, b)));
    }

    @Test
    void shouldTreatZeroMaxConcurrencyAsUnlimited() {
        ModelCandidate unlimited = candidate("unlimited", 5, 100, 0, 999);

        ModelCandidate selected = selector.select(List.of(unlimited));

        assertEquals("unlimited", selected.modelId());
    }

    @Test
    void shouldSelectWeightedCandidateWithinSamePriorityGroup() {
        ModelCandidate a = candidate("a", 5, 100, 0, 0);
        ModelCandidate b = candidate("b", 5, 100, 0, 0);

        for (int i = 0; i < 20; i++) {
            ModelCandidate selected = selector.select(List.of(a, b));
            assertEquals(5, selected.priority());
        }
    }
}
