package com.macro.mall.portal.service.impl;

import com.github.pagehelper.PageHelper;
import com.macro.mall.common.api.CommonPage;
import com.macro.mall.mapper.OmsOrderReturnApplyMapper;
import com.macro.mall.model.OmsOrderReturnApply;
import com.macro.mall.model.OmsOrderReturnApplyExample;
import com.macro.mall.portal.domain.OmsOrderReturnApplyParam;
import com.macro.mall.portal.service.OmsPortalOrderReturnApplyService;
import com.macro.mall.portal.service.UmsMemberService;
import com.macro.mall.model.UmsMember;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;

/**
 * 订单退货管理Service实现类
 * Created by macro on 2018/10/17.
 */
@Service
public class OmsPortalOrderReturnApplyServiceImpl implements OmsPortalOrderReturnApplyService {
    @Autowired
    private OmsOrderReturnApplyMapper returnApplyMapper;
    @Autowired
    private UmsMemberService memberService;

    @Override
    public int create(OmsOrderReturnApplyParam returnApply) {
        OmsOrderReturnApply realApply = new OmsOrderReturnApply();
        BeanUtils.copyProperties(returnApply,realApply);
        realApply.setCreateTime(new Date());
        realApply.setStatus(0);
        return returnApplyMapper.insert(realApply);
    }

    @Override
    public CommonPage<OmsOrderReturnApply> list(Integer pageNum, Integer pageSize) {
        UmsMember member = memberService.getCurrentMember();
        PageHelper.startPage(pageNum, pageSize);
        OmsOrderReturnApplyExample example = new OmsOrderReturnApplyExample();
        example.createCriteria().andMemberUsernameEqualTo(member.getUsername());
        example.setOrderByClause("create_time desc");
        List<OmsOrderReturnApply> returnApplyList = returnApplyMapper.selectByExample(example);
        return CommonPage.restPage(returnApplyList);
    }

    @Override
    public OmsOrderReturnApply getDetail(Long id) {
        UmsMember member = memberService.getCurrentMember();
        OmsOrderReturnApply returnApply = returnApplyMapper.selectByPrimaryKey(id);
        // 验证是否为当前用户的退货申请
        if (returnApply != null && returnApply.getMemberUsername().equals(member.getUsername())) {
            return returnApply;
        }
        return null;
    }

    @Override
    public List<OmsOrderReturnApply> getByOrderId(Long orderId) {
        UmsMember member = memberService.getCurrentMember();
        OmsOrderReturnApplyExample example = new OmsOrderReturnApplyExample();
        example.createCriteria()
                .andOrderIdEqualTo(orderId)
                .andMemberUsernameEqualTo(member.getUsername());
        example.setOrderByClause("create_time desc");
        return returnApplyMapper.selectByExample(example);
    }
}
