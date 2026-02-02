import request from '@/utils/requestUtil'
import Request from '@/js_sdk/luch-request/request.js'

// 创建专门用于mall-search服务的请求实例
const searchHttp = new Request()
searchHttp.setConfig((config) => {
	config.baseUrl = 'http://localhost:8081' // mall-search服务端口
	config.header = {
		'content-type': 'application/json;charset=UTF-8'
	}
	return config
})

searchHttp.validateStatus = (statusCode) => {
	return statusCode === 200
}

searchHttp.interceptor.request((config, cancel) => {
	const token = uni.getStorageSync('token');
	if(token){
		config.header = {
			'Authorization': token,
			...config.header
		}
	}
	return config
})

searchHttp.interceptor.response((response) => {
	const res = response.data;
	if (res.code !== 200) {
		uni.showToast({
			title: res.message,
			duration: 1500
		})
		return Promise.reject(response);
	} else {
		return response.data;
	}
}, (response) => {
	console.log('response error', response);
	uni.showToast({
		title: response.errMsg,
		duration: 1500
	})
	return Promise.reject(response);
})

// 使用mall-search服务的Elasticsearch搜索
export function searchProductListByES(params) {
	// 清理参数：移除null、undefined和空字符串，确保类型正确
	const cleanParams = {};
	
	// keyword: String类型
	if (params.keyword !== null && params.keyword !== undefined && params.keyword !== '' && params.keyword !== 'undefined') {
		cleanParams.keyword = String(params.keyword).trim();
	}
	
	// brandId: Long类型
	if (params.brandId !== null && params.brandId !== undefined && params.brandId !== '' && params.brandId !== 'undefined') {
		const brandId = Number(params.brandId);
		if (!isNaN(brandId)) {
			cleanParams.brandId = brandId;
		}
	}
	
	// productCategoryId: Long类型
	if (params.productCategoryId !== null && params.productCategoryId !== undefined && params.productCategoryId !== '' && params.productCategoryId !== 'undefined') {
		const categoryId = Number(params.productCategoryId);
		if (!isNaN(categoryId)) {
			cleanParams.productCategoryId = categoryId;
		}
	}
	
	// pageNum: Integer类型，ES从0开始，前端从1开始，需要转换
	// 前端传递的pageNum从1开始，ES需要从0开始，所以减1
	const pageNum = params.pageNum !== null && params.pageNum !== undefined ? Number(params.pageNum) : 1;
	cleanParams.pageNum = Math.max(0, pageNum - 1); // 转换为ES的pageNum（从0开始）
	
	// pageSize: Integer类型，默认6
	cleanParams.pageSize = params.pageSize !== null && params.pageSize !== undefined ? Number(params.pageSize) : 6;
	
	// sort: Integer类型，默认0
	cleanParams.sort = params.sort !== null && params.sort !== undefined ? Number(params.sort) : 0;
	
	return searchHttp.request({
		method: 'GET',
		url: '/esProduct/search',
		params: cleanParams
	})
}

// 使用mall-portal服务的数据库搜索（保留作为备用）
export function searchProductList(params) {
	return request({
		method: 'GET',
		url: '/product/search',
		params: params
	})
}

export function fetchCategoryTreeList() {
	return request({
		method: 'GET',
		url: '/product/categoryTreeList'
	})
}

export function fetchProductDetail(id) {
	return request({
		method: 'GET',
		url: '/product/detail/'+id
	})
}
