<template>
	<view class="container">
		<view class="status-section">
			<view class="status-info">
				<text class="status-label">申请状态</text>
				<text class="status-text" :class="getStatusClass(returnApply.status)">{{getStatusText(returnApply.status)}}</text>
			</view>
		</view>
		
		<view class="goods-section">
			<view class="section-title">退货商品</view>
			<view class="goods-item">
				<image class="goods-img" :src="returnApply.productPic" mode="aspectFill"></image>
				<view class="goods-detail">
					<text class="goods-name clamp">{{returnApply.productName}}</text>
					<text class="goods-attr">{{returnApply.productAttr | formatProductAttr}}</text>
					<view class="goods-meta">
						<text class="price">￥{{returnApply.productPrice}}</text>
						<text class="count">退货数量：{{returnApply.productCount}}</text>
					</view>
				</view>
			</view>
		</view>
		
		<view class="info-section">
			<view class="section-title">申请信息</view>
			<view class="info-item">
				<text class="label">订单编号</text>
				<text class="value">{{returnApply.orderSn}}</text>
			</view>
			<view class="info-item">
				<text class="label">申请时间</text>
				<text class="value">{{returnApply.createTime | formatDateTime}}</text>
			</view>
			<view class="info-item" v-if="returnApply.handleTime">
				<text class="label">处理时间</text>
				<text class="value">{{returnApply.handleTime | formatDateTime}}</text>
			</view>
			<view class="info-item">
				<text class="label">退货原因</text>
				<text class="value">{{returnApply.reason}}</text>
			</view>
			<view class="info-item">
				<text class="label">问题描述</text>
				<text class="value">{{returnApply.description}}</text>
			</view>
			<view class="info-item" v-if="returnApply.handleNote">
				<text class="label">处理备注</text>
				<text class="value">{{returnApply.handleNote}}</text>
			</view>
			<view class="info-item" v-if="returnApply.returnAmount">
				<text class="label">退款金额</text>
				<text class="value price">￥{{returnApply.returnAmount}}</text>
			</view>
		</view>
		
		<view class="proof-section" v-if="returnApply.proofPics && returnApply.proofPics.length > 0">
			<view class="section-title">凭证图片</view>
			<view class="proof-images">
				<image 
					v-for="(pic, index) in proofPicList" 
					:key="index" 
					class="proof-img" 
					:src="pic" 
					mode="aspectFill"
					@click="previewImage(index)"
				></image>
			</view>
		</view>
		
		<view class="contact-section">
			<view class="section-title">联系方式</view>
			<view class="info-item">
				<text class="label">退货人姓名</text>
				<text class="value">{{returnApply.returnName}}</text>
			</view>
			<view class="info-item">
				<text class="label">退货人电话</text>
				<text class="value">{{returnApply.returnPhone}}</text>
			</view>
		</view>
	</view>
</template>

<script>
	import {
		fetchReturnApplyDetail
	} from '@/api/order.js';
	import {
		formatDate
	} from '@/utils/date';
	
	export default {
		data() {
			return {
				returnId: null,
				returnApply: {}
			}
		},
		computed: {
			proofPicList() {
				if (!this.returnApply.proofPics) {
					return [];
				}
				return this.returnApply.proofPics.split(',').filter(pic => pic.trim() !== '');
			}
		},
		onLoad(options) {
			this.returnId = options.id;
			this.loadData();
		},
		filters: {
			formatProductAttr(jsonAttr) {
				if (!jsonAttr) return '';
				try {
					let attrArr = JSON.parse(jsonAttr);
					let attrStr = '';
					for (let attr of attrArr) {
						attrStr += attr.key + ':' + attr.value + ';';
					}
					return attrStr;
				} catch (e) {
					return jsonAttr;
				}
			},
			formatDateTime(time) {
				if (time == null || time === '') {
					return 'N/A';
				}
				let date = new Date(time);
				return formatDate(date, 'yyyy-MM-dd hh:mm:ss');
			}
		},
		methods: {
			// 加载数据
			loadData() {
				fetchReturnApplyDetail(this.returnId).then(response => {
					this.returnApply = response.data;
				}).catch(() => {
					uni.showToast({
						title: '加载失败',
						icon: 'none'
					});
				});
			},
			// 获取状态文本
			getStatusText(status) {
				const statusMap = {
					0: '待处理',
					1: '退货中',
					2: '已完成',
					3: '已拒绝'
				};
				return statusMap[status] || '未知';
			},
			// 获取状态样式类
			getStatusClass(status) {
				const classMap = {
					0: 'status-pending',
					1: 'status-processing',
					2: 'status-success',
					3: 'status-rejected'
				};
				return classMap[status] || '';
			},
			// 预览图片
			previewImage(index) {
				uni.previewImage({
					urls: this.proofPicList,
					current: index
				});
			}
		}
	}
</script>

<style lang="scss">
	page {
		background: $page-color-base;
	}
	
	.container {
		padding-bottom: 40upx;
	}
	
	.status-section {
		background: #fff;
		padding: 40upx 30upx;
		margin-bottom: 16upx;
		
		.status-info {
			display: flex;
			justify-content: space-between;
			align-items: center;
			
			.status-label {
				font-size: $font-base;
				color: $font-color-dark;
			}
			
			.status-text {
				font-size: $font-lg;
				font-weight: bold;
				
				&.status-pending {
					color: #ff9800;
				}
				
				&.status-processing {
					color: #2196f3;
				}
				
				&.status-success {
					color: #4caf50;
				}
				
				&.status-rejected {
					color: #f44336;
				}
			}
		}
	}
	
	.goods-section,
	.info-section,
	.proof-section,
	.contact-section {
		background: #fff;
		margin-bottom: 16upx;
		padding: 30upx;
		
		.section-title {
			font-size: $font-lg;
			color: $font-color-dark;
			font-weight: bold;
			margin-bottom: 30upx;
			padding-bottom: 20upx;
			border-bottom: 1px solid $border-color-light;
		}
		
		.goods-item {
			display: flex;
			
			.goods-img {
				width: 200upx;
				height: 200upx;
				border-radius: 8upx;
				margin-right: 20upx;
			}
			
			.goods-detail {
				flex: 1;
				display: flex;
				flex-direction: column;
				
				.goods-name {
					font-size: $font-base + 2upx;
					color: $font-color-dark;
					margin-bottom: 10upx;
				}
				
				.goods-attr {
					font-size: $font-sm;
					color: $font-color-light;
					margin-bottom: 10upx;
				}
				
				.goods-meta {
					display: flex;
					align-items: center;
					margin-top: auto;
					
					.price {
						font-size: $font-lg;
						color: $uni-color-primary;
						
						&:before {
							content: '￥';
							font-size: $font-sm;
						}
					}
					
					.count {
						font-size: $font-sm;
						color: $font-color-light;
						margin-left: 20upx;
					}
				}
			}
		}
		
		.info-item {
			display: flex;
			justify-content: space-between;
			align-items: flex-start;
			padding: 20upx 0;
			border-bottom: 1px solid $border-color-light;
			
			&:last-child {
				border-bottom: none;
			}
			
			.label {
				font-size: $font-base;
				color: $font-color-dark;
				width: 150upx;
				flex-shrink: 0;
			}
			
			.value {
				flex: 1;
				font-size: $font-base;
				color: $font-color-base;
				text-align: right;
				
				&.price {
					color: $uni-color-primary;
					font-weight: bold;
				}
			}
		}
		
		.proof-images {
			display: flex;
			flex-wrap: wrap;
			
			.proof-img {
				width: 200upx;
				height: 200upx;
				border-radius: 8upx;
				margin-right: 20upx;
				margin-bottom: 20upx;
			}
		}
	}
</style>
