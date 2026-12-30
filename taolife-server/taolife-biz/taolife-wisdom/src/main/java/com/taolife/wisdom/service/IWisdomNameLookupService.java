package com.taolife.wisdom.service;

/**
 * 养生知识名称查询服务接口
 * 供其他业务模块按名称查询食材/穴位/经络 ID，避免跨模块直接访问 Mapper
 *
 * @author 文二
 */
public interface IWisdomNameLookupService {

    /**
     * 按名称查询食材ID
     *
     * @param name 食材名称
     * @return 食材ID，不存在返回 null
     */
    String getFoodIdByName(String name);

    /**
     * 按名称查询穴位ID
     *
     * @param name 穴位名称
     * @return 穴位ID，不存在返回 null
     */
    String getAcupointIdByName(String name);

    /**
     * 按名称查询经络ID
     *
     * @param name 经络名称
     * @return 经络ID，不存在返回 null
     */
    String getMeridianIdByName(String name);
}
