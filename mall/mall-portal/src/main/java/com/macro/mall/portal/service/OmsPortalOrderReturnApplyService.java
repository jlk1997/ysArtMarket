package com.macro.mall.portal.service;

import com.macro.mall.common.api.CommonPage;
import com.macro.mall.model.OmsOrderReturnApply;
import com.macro.mall.portal.domain.OmsOrderReturnApplyParam;

import java.util.List;

/**
 * 前台订单退货管理Service
 * Created by macro on 2018/10/17.
 */
public interface OmsPortalOrderReturnApplyService {
    /**
     * 提交申请
     */
    int create(OmsOrderReturnApplyParam returnApply);

    /**
     * 分页查询退货申请列表
     */
    CommonPage<OmsOrderReturnApply> list(Integer pageNum, Integer pageSize);

    /**
     * 根据ID获取退货申请详情
     */
    OmsOrderReturnApply getDetail(Long id);

    /**
     * 根据订单ID查询退货申请
     */
    List<OmsOrderReturnApply> getByOrderId(Long orderId);
}
