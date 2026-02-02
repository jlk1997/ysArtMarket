<template>
	<view class="container">
		<view class="user-section">
			<image class="bg" src="/static/user-bg.jpg"></image>
			<view class="portrait-box" @click="chooseAvatar">
				<image class="portrait" :src="formData.icon || '/static/missing-face.png'"></image>
				<text class="pt-upload-btn yticon icon-paizhao"></text>
			</view>
			<text class="avatar-tip">点击更换头像</text>
		</view>
		
		<view class="form-section">
			<view class="form-item">
				<text class="label">昵称</text>
				<input class="input" v-model="formData.nickname" placeholder="请输入昵称" maxlength="20"/>
			</view>
			<view class="form-item">
				<text class="label">用户名</text>
				<text class="value">{{userInfo.username || ''}}</text>
			</view>
			<view class="form-item">
				<text class="label">手机号</text>
				<text class="value">{{userInfo.phone || ''}}</text>
			</view>
			<view class="form-item" @click="showGenderPicker = true">
				<text class="label">性别</text>
				<text class="value">{{genderText}}</text>
				<text class="yticon icon-you"></text>
			</view>
			<view class="form-item" @click="showBirthdayPicker = true">
				<text class="label">生日</text>
				<text class="value">{{formData.birthday || '请选择'}}</text>
				<text class="yticon icon-you"></text>
			</view>
			<view class="form-item">
				<text class="label">城市</text>
				<input class="input" v-model="formData.city" placeholder="请输入城市" maxlength="50"/>
			</view>
			<view class="form-item">
				<text class="label">职业</text>
				<input class="input" v-model="formData.job" placeholder="请输入职业" maxlength="50"/>
			</view>
			<view class="form-item">
				<text class="label">个性签名</text>
				<textarea class="textarea" v-model="formData.personalizedSignature" placeholder="请输入个性签名" maxlength="200"></textarea>
			</view>
		</view>
		
		<button class="save-btn" @click="saveInfo" :disabled="saving">保存</button>
		
		<!-- 性别选择器 -->
		<picker mode="selector" :range="genderOptions" :value="genderIndex" @change="onGenderChange" v-if="showGenderPicker">
		</picker>
		
		<!-- 日期选择器 -->
		<picker mode="date" :value="formData.birthday" @change="onBirthdayChange" v-if="showBirthdayPicker">
		</picker>
	</view>
</template>

<script>
	import {  
	    mapState,
	    mapMutations
	} from 'vuex';
	import {
		updateMemberInfo,
		memberInfo
	} from '@/api/member.js';
	
	export default {
		data() {
			return {
				formData: {
					nickname: '',
					icon: '',
					gender: 0,
					birthday: '',
					city: '',
					job: '',
					personalizedSignature: ''
				},
				saving: false,
				genderOptions: ['未知', '男', '女'],
				genderIndex: 0,
				showGenderPicker: false,
				showBirthdayPicker: false
			};
		},
		computed: {
			...mapState(['userInfo']),
			genderText() {
				const texts = ['未知', '男', '女'];
				return texts[this.formData.gender] || '未知';
			}
		},
		onLoad() {
			this.loadUserInfo();
		},
		methods: {
			...mapMutations(['login']),
			// 加载用户信息
			loadUserInfo() {
				memberInfo().then(response => {
					const info = response.data;
					this.formData = {
						nickname: info.nickname || '',
						icon: info.icon || '',
						gender: info.gender != null ? info.gender : 0,
						birthday: info.birthday || '',
						city: info.city || '',
						job: info.job || '',
						personalizedSignature: info.personalizedSignature || ''
					};
					this.genderIndex = this.formData.gender;
					// 更新Vuex中的用户信息
					this.login(info);
				}).catch(() => {
					uni.showToast({
						title: '加载用户信息失败',
						icon: 'none'
					});
				});
			},
			// 选择头像
			chooseAvatar() {
				uni.chooseImage({
					count: 1,
					sizeType: ['compressed'],
					sourceType: ['album', 'camera'],
					success: (res) => {
						// 这里应该上传到服务器，暂时使用本地路径
						// 实际项目中需要调用文件上传接口
						this.formData.icon = res.tempFilePaths[0];
						// TODO: 上传图片到服务器，获取URL后更新formData.icon
						uni.showToast({
							title: '头像上传功能待实现',
							icon: 'none'
						});
					}
				});
			},
			// 性别选择
			onGenderChange(e) {
				this.genderIndex = e.detail.value;
				this.formData.gender = parseInt(e.detail.value);
				this.showGenderPicker = false;
			},
			// 生日选择
			onBirthdayChange(e) {
				this.formData.birthday = e.detail.value;
				this.showBirthdayPicker = false;
			},
			// 保存信息
			saveInfo() {
				if (!this.formData.nickname || this.formData.nickname.trim() === '') {
					uni.showToast({
						title: '请输入昵称',
						icon: 'none'
					});
					return;
				}
				
				this.saving = true;
				updateMemberInfo(this.formData).then(response => {
					uni.showToast({
						title: '保存成功',
						icon: 'success'
					});
					// 更新Vuex中的用户信息
					this.login(response.data);
					// 返回上一页
					setTimeout(() => {
						uni.navigateBack();
					}, 1500);
				}).catch(() => {
					this.saving = false;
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
	
	.user-section {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		height: 460upx;
		padding: 40upx 30upx 0;
		position: relative;
		
		.bg {
			position: absolute;
			left: 0;
			top: 0;
			width: 100%;
			height: 100%;
			filter: blur(1px);
			opacity: .7;
		}
		
		.portrait-box {
			width: 200upx;
			height: 200upx;
			border: 6upx solid #fff;
			border-radius: 50%;
			position: relative;
			z-index: 2;
			
			.portrait {
				position: relative;
				width: 100%;
				height: 100%;
				border-radius: 50%;
			}
			
			.pt-upload-btn {
				position: absolute;
				right: 0;
				bottom: 10upx;
				line-height: 1;
				z-index: 5;
				font-size: 48upx;
				color: #fff;
				padding: 4upx 6upx;
				border-radius: 6upx;
				background: rgba(0,0,0,.4);
			}
		}
		
		.avatar-tip {
			margin-top: 20upx;
			font-size: $font-sm;
			color: $font-color-light;
			z-index: 2;
		}
	}
	
	.form-section {
		background: #fff;
		margin: 20upx 30upx;
		border-radius: 10upx;
		overflow: hidden;
		
		.form-item {
			display: flex;
			align-items: center;
			padding: 30upx;
			border-bottom: 1px solid $border-color-light;
			
			&:last-child {
				border-bottom: none;
			}
			
			.label {
				width: 150upx;
				font-size: $font-base;
				color: $font-color-dark;
			}
			
			.input {
				flex: 1;
				font-size: $font-base;
				color: $font-color-dark;
				text-align: right;
			}
			
			.textarea {
				flex: 1;
				font-size: $font-base;
				color: $font-color-dark;
				min-height: 100upx;
				text-align: right;
			}
			
			.value {
				flex: 1;
				font-size: $font-base;
				color: $font-color-base;
				text-align: right;
			}
			
			.icon-you {
				margin-left: 20upx;
				font-size: $font-base;
				color: #888;
			}
		}
	}
	
	.save-btn {
		width: 630upx;
		height: 76upx;
		line-height: 76upx;
		border-radius: 50px;
		margin: 40upx auto;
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
</style>
