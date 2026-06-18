// 共享工具函数库
const Utils = {
    // 防抖函数
    debounce: function(func, wait) {
        let timeout;
        return function executedFunction(...args) {
            const later = () => {
                clearTimeout(timeout);
                func(...args);
            };
            clearTimeout(timeout);
            timeout = setTimeout(later, wait);
        };
    },

    // 节流函数
    throttle: function(func, limit) {
        let inThrottle;
        return function executedFunction(...args) {
            if (!inThrottle) {
                func(...args);
                inThrottle = true;
                setTimeout(() => inThrottle = false, limit);
            }
        };
    },

    // 安全的JSON解析
    safeJsonParse: function(str, defaultValue = null) {
        try {
            return JSON.parse(str);
        } catch {
            return defaultValue;
        }
    },

    // 输入消毒（防止XSS）
    sanitizeInput: function(input) {
        if (!input) return '';
        return String(input)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#039;');
    },

    // 格式化数字
    formatNumber: function(num, decimals = 0) {
        return Number(num).toLocaleString('zh-CN', {
            minimumFractionDigits: decimals,
            maximumFractionDigits: decimals
        });
    },

    // 生成UUID
    generateUUID: function() {
        return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
            const r = Math.random() * 16 | 0;
            const v = c === 'x' ? r : (r & 0x3 | 0x8);
            return v.toString(16);
        });
    },

    // 深拷贝
    deepClone: function(obj) {
        return JSON.parse(JSON.stringify(obj));
    },

    // 获取URL参数
    getUrlParam: function(name) {
        const urlParams = new URLSearchParams(window.location.search);
        return urlParams.get(name);
    },

    // 设置Cookie
    setCookie: function(name, value, days) {
        const date = new Date();
        date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000));
        const expires = "expires=" + date.toUTCString();
        document.cookie = name + "=" + value + ";" + expires + ";path=/";
    },

    // 获取Cookie
    getCookie: function(name) {
        const value = " " + document.cookie;
        const parts = value.split(" " + name + "=");
        if (parts.length === 2) return parts.pop().split(";").shift();
        return null;
    },

    // 删除Cookie
    deleteCookie: function(name) {
        document.cookie = name + "=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;";
    },

    // 显示通知
    showNotification: function(message, type = 'info') {
        const types = {
            info: '#3B82F6',
            success: '#10B981',
            warning: '#F59E0B',
            error: '#EF4444'
        };

        const notification = document.createElement('div');
        notification.className = 'fixed top-4 right-4 z-50 px-6 py-4 rounded-lg shadow-lg animate-fadeIn';
        notification.style.backgroundColor = types[type] || types.info;
        notification.style.color = '#fff';
        notification.style.maxWidth = '300px';
        notification.textContent = message;

        document.body.appendChild(notification);

        setTimeout(() => {
            notification.style.opacity = '0';
            notification.style.transform = 'translateX(20px)';
            notification.style.transition = 'all 0.3s';
            setTimeout(() => notification.remove(), 300);
        }, 3000);
    },

    // 加载状态管理
    LoadingManager: {
        show: function(message = '加载中...') {
            const loader = document.createElement('div');
            loader.id = 'app-loader';
            loader.className = 'fixed inset-0 bg-black/50 flex items-center justify-center z-[100]';
            loader.innerHTML = `
                <div class="bg-white rounded-xl p-6 flex flex-col items-center">
                    <div class="w-10 h-10 border-4 border-blue-500 border-t-transparent rounded-full animate-spin mb-4"></div>
                    <span class="text-gray-700 font-medium">${message}</span>
                </div>
            `;
            document.body.appendChild(loader);
        },
        hide: function() {
            const loader = document.getElementById('app-loader');
            if (loader) loader.remove();
        }
    }
};

// 响应式检测
const Responsive = {
    isMobile: function() {
        return window.innerWidth < 768;
    },
    isTablet: function() {
        return window.innerWidth >= 768 && window.innerWidth < 1024;
    },
    isDesktop: function() {
        return window.innerWidth >= 1024;
    },
    getBreakpoint: function() {
        if (this.isMobile()) return 'sm';
        if (this.isTablet()) return 'md';
        return 'lg';
    }
};

// 导出
if (typeof module !== 'undefined' && module.exports) {
    module.exports = { Utils, Responsive };
}