// appConfig.js

//配置API请求的基础路径
export const API_BASE_URL = 'http://localhost:8085';
//是否启用支付宝支付
export const USE_ALIPAY = false;

//搜索方式配置
// true: 使用Elasticsearch搜索（需要先导入数据，性能好，支持分词）
// false: 使用数据库搜索（实时搜索，无需导入，但性能较差）
export const USE_ELASTICSEARCH_SEARCH = true;