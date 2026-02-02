import Vue from 'vue'
import store from './store'
import App from './App'

const msg = (title, duration=1500, mask=false, icon='none')=>{
	//统一提示方便全局修改
	if(Boolean(title) === false){
		return;
	}
	uni.showToast({
		title,
		duration,
		mask,
		icon
	});
}

const prePage = ()=>{
	let pages = getCurrentPages();
	let prePage = pages[pages.length - 2];
	// #ifdef H5
	return prePage;
	// #endif
	return prePage.$vm;
}

Vue.config.productionTip = false
Vue.prototype.$fire = new Vue();
Vue.prototype.$store = store;
Vue.prototype.$api = {msg, prePage};

// 全局处理未捕获的Promise rejection（避免浏览器扩展引起的错误提示）
if (typeof window !== 'undefined') {
	window.addEventListener('unhandledrejection', function(event) {
		// 忽略浏览器扩展相关的错误
		if (event.reason && event.reason.message && 
			event.reason.message.includes('message channel closed')) {
			event.preventDefault();
			return;
		}
		// 其他错误可以正常处理
		console.error('Unhandled promise rejection:', event.reason);
	});
}

App.mpType = 'app'

const app = new Vue({
    ...App
})
app.$mount()