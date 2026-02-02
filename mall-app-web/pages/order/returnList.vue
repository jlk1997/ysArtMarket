<template>
	<view class="container">
		<empty v-if="returnList==null||returnList.length === 0"></empty>
		
		<view v-for="(item, index) in returnList" :key="index" class="return-item" @click="showReturnDetail(item.id)">
			<view class="item-header b-b">
				<text class="order-sn">订单号：{{item.orderSn}}</text>
				<text class="status" :class="getStatusClass(item.status)">{{getStatusText(item.status)}}</text>
			</view>
			
			<view class="goods-info">
				<image class="goods-img" :src="item.productPic" mode="aspectFill"></image>
				<view class="goods-detail">
					<text class="goods-name clamp">{{item.productName}}</text>
					<text class="goods-attr">{{item.productAttr | formatProductAttr}}</text>
					<view class="goods-meta">
						<text class="price">￥{{item.productPrice}}</text>
						<text class="count">x {{item.productCount}}</text>
					</view>
				</view>
			</view>
			
			<view class="item-footer">
				<text class="time">申请时间：{{item.createTime | formatDateTime}}</text>
				<text class="yticon icon-you"></text>
			</view>
		</view>
		
		<uni-load-more :status="loadingType"></uni-load-more>
	</view>
</template>

<script>
	import uniLoadMore from '@/components/uni-load-more/uni-load-more.vue';
	import empty from "@/components/empty";
	import {
		fetchReturnApplyList
	} from '@/api/order.js';
	import {
		formatDate
	} from '@/utils/date';
	
	export default {
		components: {
			uniLoadMore,
			empty
		},
		data() {
			return {
				returnList: [],
				loadingType: 'more',
				pageParam: {
					pageNum: 1,
					pageSize: 10
				}
			}
		},
		onLoad() {
			this.loadData();
		},
		onReachBottom() {
			this.loadData('add');
		},
		onPullDownRefresh() {
			this.loadData('refresh');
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
			loadData(type = 'refresh') {
				if (type === 'refresh') {
					this.pageParam.pageNum = 1;
				} else {
					this.pageParam.pageNum++;
				}
				
				if (this.loadingType === 'loading') {
					return;
				}
				
				this.loadingType = 'loading';
				fetchReturnApplyList(this.pageParam).then(response => {
					let list = response.data.list;
					if (type === 'refresh') {
						this.returnList = list;
						uni.stopPullDownRefresh();
					} else {
						if (list != null && list.length > 0) {
							this.returnList = this.returnList.concat(list);
						}
					}
					
					if (list == null || list.length < this.pageParam.pageSize) {
						this.loadingType = 'noMore';
					} else {
						this.loadingType = 'more';
					}
				}).catch(() => {
					this.loadingType = 'more';
					if (type === 'refresh') {
						uni.stopPullDownRefresh();
					}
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
			// 查看详情
			showReturnDetail(id) {
				uni.navigateTo({
					url: `/pages/order/returnDetail?id=${id}`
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
		padding-bottom: 20upx;
	}
	
	.return-item {
		background: #fff;
		margin-top: 16upx;
		padding: 30upx;
		
		.item-header {
			display: flex;
			justify-content: space-between;
			align-items: center;
			padding-bottom: 20upx;
			margin-bottom: 20upx;
			
			.order-sn {
				font-size: $font-base;
				color: $font-color-dark;
			}
			
			.status {
				font-size: $font-base;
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
		
		.goods-info {
			display: flex;
			margin-bottom: 20upx;
			
			.goods-img {
				width: 160upx;
				height: 160upx;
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
		
		.item-footer {
			display: flex;
			justify-content: space-between;
			align-items: center;
			padding-top: 20upx;
			border-top: 1px solid $border-color-light;
			
			.time {
				font-size: $font-sm;
				color: $font-color-light;
			}
			
			.icon-you {
				font-size: $font-base;
				color: #888;
			}
		}
	}
</style>
