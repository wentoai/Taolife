package com.taolife.wisdom.service.impl;

import com.taolife.wisdom.entity.Acupoint;
import com.taolife.wisdom.entity.Food;
import com.taolife.wisdom.entity.Meridian;
import com.taolife.wisdom.mapper.AcupointMapper;
import com.taolife.wisdom.mapper.FoodMapper;
import com.taolife.wisdom.mapper.MeridianMapper;
import com.taolife.wisdom.service.IWisdomNameLookupService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

/**
 * 养生知识名称查询服务实现
 *
 * @author 文二
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class WisdomNameLookupServiceImpl implements IWisdomNameLookupService {

    private final FoodMapper foodMapper;
    private final AcupointMapper acupointMapper;
    private final MeridianMapper meridianMapper;

    /**
     * 按名称查询食材ID
     *
     * @param name 食材名称
     * @return 食材ID，不存在返回 null
     */
    @Override
    public String getFoodIdByName(String name) {
        Food food = foodMapper.selectByName(name);
        return food != null ? food.getId() : null;
    }

    /**
     * 按名称查询穴位ID
     *
     * @param name 穴位名称
     * @return 穴位ID，不存在返回 null
     */
    @Override
    public String getAcupointIdByName(String name) {
        Acupoint acupoint = acupointMapper.selectByName(name);
        return acupoint != null ? acupoint.getId() : null;
    }

    /**
     * 按名称查询经络ID
     *
     * @param name 经络名称
     * @return 经络ID，不存在返回 null
     */
    @Override
    public String getMeridianIdByName(String name) {
        Meridian meridian = meridianMapper.selectByName(name);
        return meridian != null ? meridian.getId() : null;
    }
}
