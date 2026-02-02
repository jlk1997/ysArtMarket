<template>
	<view class="container">
		<view class="left-bottom-sign"></view>
		<view class="back-btn yticon icon-zuojiantou-up" @click="navBack"></view>
		<view class="right-top-sign"></view>
		<!-- 设置白色背景防止软键盘把下部绝对定位元素顶上来盖住输入框等 -->
		<view class="wrapper">
			<view class="left-top-sign">REGISTER</view>
			<view class="welcome">
				欢迎注册！
			</view>
			<view class="input-content">
				<view class="input-item">
					<text class="tit">用户名</text>
					<input type="text" v-model="username" placeholder="请输入用户名" maxlength="20"/>
				</view>
				<view class="input-item">
					<text class="tit">手机号</text>
					<input type="number" v-model="telephone" placeholder="请输入手机号" maxlength="11"/>
				</view>
				<view class="input-item">
					<text class="tit">验证码</text>
					<view class="auth-code-wrapper">
						<input type="number" v-model="authCode" placeholder="请输入验证码" maxlength="6" class="auth-code-input"/>
						<button class="auth-code-btn" @click="getAuthCode" :disabled="codeBtnDisabled">
							{{codeBtnText}}
						</button>
					</view>
				</view>
				<view class="input-item">
					<text class="tit">密码</text>
					<input type="text" v-model="password" placeholder="8-18位不含特殊字符的数字、字母组合" placeholder-class="input-empty" maxlength="20"
					 password @confirm="toRegister" />
				</view>
				<view class="input-item">
					<text class="tit">确认密码</text>
					<input type="text" v-model="confirmPassword" placeholder="请再次输入密码" placeholder-class="input-empty" maxlength="20"
					 password @confirm="toRegister" />
				</view>
			</view>
			<button class="confirm-btn" @click="toRegister" :disabled="registering">注册</button>
			<view class="login-section">
				已有账号?
				<text @click="toLogin">立即登录</text>
			</view>
		</view>
	</view>
</template>

<script>
	import {
		memberRegister,
		getAuthCode
	} from '@/api/member.js';
	export default {
		data() {
			return {
				username: '',
				telephone: '',
				authCode: '',
				password: '',
				confirmPassword: '',
				registering: false,
				codeBtnDisabled: false,
				codeBtnText: '获取验证码',
				countdown: 60
			}
		},
		onLoad() {
		},
		methods: {
			navBack() {
				uni.navigateBack();
			},
			toLogin() {
				uni.navigateTo({
					url: '/pages/public/login'
				});
			},
			// 获取验证码
			async getAuthCode() {
				if (!this.telephone) {
					uni.showToast({
						title: '请输入手机号',
						icon: 'none'
					});
					return;
				}
				// 简单的手机号验证
				const phoneReg = /^1[3-9]\d{9}$/;
				if (!phoneReg.test(this.telephone)) {
					uni.showToast({
						title: '请输入正确的手机号',
						icon: 'none'
					});
					return;
				}
				
				try {
					await getAuthCode(this.telephone);
					uni.showToast({
						title: '验证码已发送',
						icon: 'success'
					});
					// 开始倒计时
					this.startCountdown();
				} catch (error) {
					console.error('获取验证码失败:', error);
				}
			},
			// 倒计时
			startCountdown() {
				this.codeBtnDisabled = true;
				this.codeBtnText = `${this.countdown}秒后重新获取`;
				const timer = setInterval(() => {
					this.countdown--;
					if (this.countdown > 0) {
						this.codeBtnText = `${this.countdown}秒后重新获取`;
					} else {
						clearInterval(timer);
						this.codeBtnDisabled = false;
						this.codeBtnText = '获取验证码';
						this.countdown = 60;
					}
				}, 1000);
			},
			// 注册
			async toRegister() {
				// 验证输入
				if (!this.username) {
					uni.showToast({
						title: '请输入用户名',
						icon: 'none'
					});
					return;
				}
				if (!this.telephone) {
					uni.showToast({
						title: '请输入手机号',
						icon: 'none'
					});
					return;
				}
				const phoneReg = /^1[3-9]\d{9}$/;
				if (!phoneReg.test(this.telephone)) {
					uni.showToast({
						title: '请输入正确的手机号',
						icon: 'none'
					});
					return;
				}
				if (!this.authCode) {
					uni.showToast({
						title: '请输入验证码',
						icon: 'none'
					});
					return;
				}
				if (!this.password) {
					uni.showToast({
						title: '请输入密码',
						icon: 'none'
					});
					return;
				}
				// 密码格式验证：8-18位不含特殊字符的数字、字母组合
				const passwordReg = /^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,18}$/;
				if (!passwordReg.test(this.password)) {
					uni.showToast({
						title: '密码格式不正确，需8-18位数字字母组合',
						icon: 'none'
					});
					return;
				}
				if (this.password !== this.confirmPassword) {
					uni.showToast({
						title: '两次输入的密码不一致',
						icon: 'none'
					});
					return;
				}
				
				this.registering = true;
				try {
					await memberRegister({
						username: this.username,
						password: this.password,
						telephone: this.telephone,
						authCode: this.authCode
					});
					uni.showToast({
						title: '注册成功',
						icon: 'success'
					});
					// 注册成功后跳转到登录页
					setTimeout(() => {
						uni.navigateTo({
							url: '/pages/public/login'
						});
					}, 1500);
				} catch (error) {
					console.error('注册失败:', error);
					this.registering = false;
				}
			},
		},

	}
</script>

<style lang='scss'>
	page {
		background: #fff;
	}

	.container {
		padding-top: 115px;
		position: relative;
		width: 100vw;
		height: 100vh;
		overflow: hidden;
		background: #fff;
	}

	.wrapper {
		position: relative;
		z-index: 90;
		background: #fff;
		padding-bottom: 40upx;
	}

	.back-btn {
		position: absolute;
		left: 40upx;
		z-index: 9999;
		padding-top: var(--status-bar-height);
		top: 40upx;
		font-size: 40upx;
		color: $font-color-dark;
	}

	.left-top-sign {
		font-size: 120upx;
		color: $page-color-base;
		position: relative;
		left: -16upx;
	}

	.right-top-sign {
		position: absolute;
		top: 80upx;
		right: -30upx;
		z-index: 95;

		&:before,
		&:after {
			display: block;
			content: "";
			width: 400upx;
			height: 80upx;
			background: #b4f3e2;
		}

		&:before {
			transform: rotate(50deg);
			border-radius: 0 50px 0 0;
		}

		&:after {
			position: absolute;
			right: -198upx;
			top: 0;
			transform: rotate(-50deg);
			border-radius: 50px 0 0 0;
		}
	}

	.left-bottom-sign {
		position: absolute;
		left: -270upx;
		bottom: -320upx;
		border: 100upx solid #d0d1fd;
		border-radius: 50%;
		padding: 180upx;
	}

	.welcome {
		position: relative;
		left: 50upx;
		top: -90upx;
		font-size: 46upx;
		color: #555;
		text-shadow: 1px 0px 1px rgba(0, 0, 0, .3);
	}

	.input-content {
		padding: 0 60upx;
	}

	.input-item {
		display: flex;
		flex-direction: column;
		align-items: flex-start;
		justify-content: center;
		padding: 0 30upx;
		background: $page-color-light;
		height: 120upx;
		border-radius: 4px;
		margin-bottom: 50upx;

		&:last-child {
			margin-bottom: 0;
		}

		.tit {
			height: 50upx;
			line-height: 56upx;
			font-size: $font-sm+2upx;
			color: $font-color-base;
		}

		input {
			height: 60upx;
			font-size: $font-base + 2upx;
			color: $font-color-dark;
			width: 100%;
		}
		
		.auth-code-wrapper {
			display: flex;
			align-items: center;
			width: 100%;
			
			.auth-code-input {
				flex: 1;
				margin-right: 20upx;
			}
			
			.auth-code-btn {
				width: 200upx;
				height: 60upx;
				line-height: 60upx;
				font-size: $font-sm;
				color: #fff;
				background: $uni-color-primary;
				border-radius: 4px;
				padding: 0;
				margin: 0;
				
				&:after {
					border: none;
				}
				
				&[disabled] {
					background: #ccc;
					color: #999;
				}
			}
		}
	}

	.confirm-btn {
		width: 630upx;
		height: 76upx;
		line-height: 76upx;
		border-radius: 50px;
		margin-top: 70upx;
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

	.login-section {
		font-size: $font-sm+2upx;
		color: $font-color-base;
		text-align: center;
		margin-top: 40upx;

		text {
			color: $font-color-spec;
			margin-left: 10upx;
		}
	}
</style>
