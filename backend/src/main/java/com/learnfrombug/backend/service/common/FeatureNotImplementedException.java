package com.learnfrombug.backend.service.common;

/**
 * 表示已登记的接口尚未实现业务逻辑。
 * 服务层抛出此异常，Web 层负责将它转换成 HTTP 501。
 */
public final class FeatureNotImplementedException extends RuntimeException {
}
