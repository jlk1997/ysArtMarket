<template>
	<view class="container">
		<view class="goods-section">
			<view class="g-header b-b">
				<text class="name">选择退货商品</text>
			</view>
			<!-- 商品列表 -->
			<view class="g-item" v-for="(item, index) in order.orderItemList" :key="item.id" @click="selectProduct(index)">
				<view class="checkbox-wrapper">
					<checkbox :checked="selectedProductIndex === index" color="#fa436a" />
				</view>
				<image :src="item.productPic"></image>
				<view class="right">
					<text class="title clamp">{{item.productName}}</text>
					<text class="spec">{{item.productAttr | formatProductAttr}}</text>
					<view class="price-box">
						<text class="price">￥{{item.productPrice}}</text>
						<text class="number">x {{item.productQuantity}}</text>
					</view>
				</view>
			</view>
		</view>

		<view class="form-section">
			<view class="form-item">
				<text class="label">退货数量</text>
				<view class="number-box-wrapper">
					<view class="number-box">
						<text class="minus" @click="decreaseQuantity">-</text>
						<input class="number-input" type="number" v-model.number="formData.productCount" :max="maxQuantity" />
						<text class="plus" @click="increaseQuantity">+</text>
					</view>
					<text class="max-tip">最多{{maxQuantity}}件</text>
				</view>
			</view>
			<view class="form-item">
				<text class="label">退货原因</text>
				<picker mode="selector" :range="reasonOptions" :value="reasonIndex" @change="onReasonChange">
					<view class="picker-view">
						<text :class="reasonIndex === -1 ? 'placeholder' : ''">{{reasonText}}</text>
						<text class="yticon icon-you"></text>
					</view>
				</picker>
			</view>
			<view class="form-item">
				<text class="label">问题描述</text>
				<textarea class="textarea" v-model="formData.description" placeholder="请详细描述退货原因，以便我们更好地处理" maxlength="500"></textarea>
			</view>
			<view class="form-item">
				<text class="label">上传凭证</text>
				<view class="upload-section">
					<view class="upload-item" v-for="(pic, index) in proofPics" :key="index">
						<image :src="pic" mode="aspectFill" @click="previewImage(index)"></image>
						<text class="delete-btn" @click="deleteImage(index)">×</text>
					</view>
					<view class="upload-btn" @click="chooseImage" v-if="proofPics.length < 9">
						<text class="yticon icon-paizhao"></text>
						<text class="upload-tip">上传图片</text>
					</view>
				</view>
			</view>
		</view>

		<view class="footer">
			<button class="submit-btn" @click="submitReturn" :disabled="submitting">提交申请</button>
		</view>
	</view>
</template>

<script>
	import {
		fetchOrderDetail
	} from '@/api/order.js';
	import {
		createReturnApply
	} from '@/api/order.js';
	import {
		memberInfo
	} from '@/api/member.js';
	import {
		mapState
	} from 'vuex';
	
	export default {
		data() {
			return {
				orderId: null,
				order: {},
				selectedProductIndex: 0,
				formData: {
					productCount: 1,
					reason: '',
					description: ''
				},
				reasonOptions: ['质量问题', '与描述不符', '尺寸不合适', '颜色/款式不喜欢', '其他'],
				reasonIndex: -1,
				proofPics: [],
				submitting: false
			}
		},
		computed: {
			...mapState(['userInfo']),
			selectedProduct() {
				if (this.order.orderItemList && this.order.orderItemList.length > 0) {
					return this.order.orderItemList[this.selectedProductIndex];
				}
				return null;
			},
			maxQuantity() {
				return this.selectedProduct ? this.selectedProduct.productQuantity : 1;
			},
			reasonText() {
				if (this.reasonIndex === -1) {
					return '请选择退货原因';
				}
				return this.reasonOptions[this.reasonIndex];
			}
		},
		onLoad(options) {
			this.orderId = options.orderId;
			this.loadOrderDetail();
			// 如果没有用户信息，尝试获取
			if (!this.userInfo || !this.userInfo.username) {
				memberInfo().then(response => {
					// 用户信息会在Vuex中自动更新
				}).catch(() => {
					console.error('获取用户信息失败');
				});
			}
		},
		filters: {
			formatProductAttr(jsonAttr) {
				if (!jsonAttr) return '';
				try {
					let attrArr = JSON.parse(jsonAttr);
					let attrStr = '';
					for (let attr of attrArr) {
						attrStr += attr.key;
						attrStr += ":";
						attrStr += attr.value;
						attrStr += ";";
					}
					return attrStr;
				} catch (e) {
					return jsonAttr;
				}
			}
		},
		methods: {
			// 加载订单详情
			loadOrderDetail() {
				fetchOrderDetail(this.orderId).then(response => {
					this.order = response.data;
					// 默认选择第一个商品
					if (this.order.orderItemList && this.order.orderItemList.length > 0) {
						this.formData.productCount = 1;
					}
				});
			},
			// 选择商品
			selectProduct(index) {
				this.selectedProductIndex = index;
				this.formData.productCount = 1;
			},
			// 减少数量
			decreaseQuantity() {
				if (this.formData.productCount > 1) {
					this.formData.productCount--;
				}
			},
			// 增加数量
			increaseQuantity() {
				if (this.formData.productCount < this.maxQuantity) {
					this.formData.productCount++;
				} else {
					uni.showToast({
						title: `最多只能退${this.maxQuantity}件`,
						icon: 'none'
					});
				}
			},
			// 选择退货原因
			onReasonChange(e) {
				this.reasonIndex = e.detail.value;
				this.formData.reason = this.reasonOptions[this.reasonIndex];
			},
			// 选择图片
			chooseImage() {
				const maxCount = 9 - this.proofPics.length;
				uni.chooseImage({
					count: maxCount,
					sizeType: ['compressed'],
					sourceType: ['album', 'camera'],
					success: (res) => {
						// 这里应该上传到服务器，暂时使用本地路径
						// TODO: 上传图片到服务器，获取URL后添加到proofPics
						this.proofPics = this.proofPics.concat(res.tempFilePaths);
						uni.showToast({
							title: '图片上传功能待实现',
							icon: 'none'
						});
					}
				});
			},
			// 预览图片
			previewImage(index) {
				uni.previewImage({
					urls: this.proofPics,
					current: index
				});
			},
			// 删除图片
			deleteImage(index) {
				this.proofPics.splice(index, 1);
			},
			// 提交退货申请
			submitReturn() {
				// 验证
				if (!this.selectedProduct) {
					uni.showToast({
						title: '请选择退货商品',
						icon: 'none'
					});
					return;
				}
				if (this.formData.productCount <= 0 || this.formData.productCount > this.maxQuantity) {
					uni.showToast({
						title: '退货数量不正确',
						icon: 'none'
					});
					return;
				}
				if (!this.formData.reason) {
					uni.showToast({
						title: '请选择退货原因',
						icon: 'none'
					});
					return;
				}
				if (!this.formData.description || this.formData.description.trim() === '') {
					uni.showToast({
						title: '请输入问题描述',
						icon: 'none'
					});
					return;
				}

				this.submitting = true;
				
				// 构建退货申请参数
				const returnApplyData = {
					orderId: this.order.id,
					productId: this.selectedProduct.productId,
					orderSn: this.order.orderSn,
					memberUsername: this.userInfo.username || '',
					returnName: this.order.receiverName,
					returnPhone: this.order.receiverPhone,
					productPic: this.selectedProduct.productPic,
					productName: this.selectedProduct.productName,
					productBrand: this.selectedProduct.productBrand || '',
					productAttr: this.selectedProduct.productAttr,
					productCount: this.formData.productCount,
					productPrice: this.selectedProduct.productPrice,
					productRealPrice: this.selectedProduct.productPrice,
					reason: this.formData.reason,
					description: this.formData.description,
					proofPics: this.proofPics.length > 0 ? this.proofPics.join(',') : ''
				};

				createReturnApply(returnApplyData).then(response => {
					uni.showToast({
						title: '退货申请已提交',
						icon: 'success'
					});
					setTimeout(() => {
						uni.navigateBack();
					}, 1500);
				}).catch(() => {
					this.submitting = false;
				});
			}
		}
	}
</script>

<style lang="scss">
	page {
		background: $page-color-base;
		padding-bottom: 120upx;
	}

	.container {
		padding-bottom: 20upx;
	}

	.goods-section {
		margin-top: 16upx;
		background: #fff;
		padding-bottom: 1px;

		.g-header {
			display: flex;
			align-items: center;
			height: 84upx;
			padding: 0 30upx;
			position: relative;

			.name {
				font-size: 30upx;
				color: $font-color-dark;
			}
		}

		.g-item {
			display: flex;
			align-items: center;
			margin: 20upx 30upx;
			padding: 20upx;
			background: #f8f8f8;
			border-radius: 8upx;

			.checkbox-wrapper {
				margin-right: 20upx;
			}

			image {
				flex-shrink: 0;
				display: block;
				width: 140upx;
				height: 140upx;
				border-radius: 4upx;
			}

			.right {
				flex: 1;
				padding-left: 24upx;
				overflow: hidden;

				.title {
					font-size: 30upx;
					color: $font-color-dark;
				}

				.spec {
					font-size: 26upx;
					color: $font-color-light;
					margin-top: 8upx;
				}

				.price-box {
					display: flex;
					align-items: center;
					font-size: 32upx;
					color: $font-color-dark;
					padding-top: 10upx;

					.price {
						margin-bottom: 4upx;
					}

					.number {
						font-size: 26upx;
						color: $font-color-base;
						margin-left: 20upx;
					}
				}
			}
		}
	}

	.form-section {
		margin-top: 16upx;
		background: #fff;
		padding: 0 30upx;

		.form-item {
			padding: 30upx 0;
			border-bottom: 1px solid $border-color-light;

			&:last-child {
				border-bottom: none;
			}

			.label {
				display: block;
				font-size: $font-base;
				color: $font-color-dark;
				margin-bottom: 20upx;
			}

			.number-box-wrapper {
				display: flex;
				align-items: center;
				justify-content: space-between;

				.number-box {
					display: flex;
					align-items: center;
					border: 1px solid $border-color-base;
					border-radius: 4upx;
					overflow: hidden;

					.minus,
					.plus {
						width: 60upx;
						height: 60upx;
						line-height: 60upx;
						text-align: center;
						font-size: 36upx;
						color: $font-color-dark;
						background: #f5f5f5;
					}

					.number-input {
						width: 100upx;
						height: 60upx;
						text-align: center;
						font-size: $font-base;
						border-left: 1px solid $border-color-base;
						border-right: 1px solid $border-color-base;
					}
				}

				.max-tip {
					font-size: $font-sm;
					color: $font-color-light;
				}
			}

			.picker-view {
				display: flex;
				align-items: center;
				justify-content: space-between;
				padding: 20upx;
				background: $page-color-light;
				border-radius: 4upx;

				.placeholder {
					color: $font-color-light;
				}

				.icon-you {
					font-size: $font-base;
					color: #888;
				}
			}

			.textarea {
				width: 100%;
				min-height: 200upx;
				padding: 20upx;
				background: $page-color-light;
				border-radius: 4upx;
				font-size: $font-base;
				color: $font-color-dark;
			}

			.upload-section {
				display: flex;
				flex-wrap: wrap;
				margin-top: 20upx;

				.upload-item {
					position: relative;
					width: 160upx;
					height: 160upx;
					margin-right: 20upx;
					margin-bottom: 20upx;
					border-radius: 8upx;
					overflow: hidden;

					image {
						width: 100%;
						height: 100%;
					}

					.delete-btn {
						position: absolute;
						top: -10upx;
						right: -10upx;
						width: 40upx;
						height: 40upx;
						line-height: 40upx;
						text-align: center;
						background: rgba(0, 0, 0, 0.6);
						color: #fff;
						border-radius: 50%;
						font-size: 32upx;
					}
				}

				.upload-btn {
					width: 160upx;
					height: 160upx;
					display: flex;
					flex-direction: column;
					align-items: center;
					justify-content: center;
					border: 2upx dashed $border-color-base;
					border-radius: 8upx;
					background: #fafafa;

					.icon-paizhao {
						font-size: 48upx;
						color: $font-color-light;
						margin-bottom: 10upx;
					}

					.upload-tip {
						font-size: $font-sm;
						color: $font-color-light;
					}
				}
			}
		}
	}

	.footer {
		position: fixed;
		left: 0;
		bottom: 0;
		width: 100%;
		height: 100upx;
		background: #fff;
		box-shadow: 0 -1px 5px rgba(0, 0, 0, .1);
		display: flex;
		align-items: center;
		justify-content: center;
		padding: 0 30upx;

		.submit-btn {
			width: 100%;
			height: 76upx;
			line-height: 76upx;
			border-radius: 50px;
			background: $uni-color-primary;
			color: #fff;
			font-size: $font-lg;

			&:after {
				border-radius: 100px;
			}

			&[disabled] {
				background: #ccc;
				color: #999;
			}
		}
	}
</style>
