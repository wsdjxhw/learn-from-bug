/**
 * 后台任务服务。负责判题和出题任务的领取、续期、重试及终态。
 * 任务执行在事务外进行。领取和结果写回使用短事务，写回前校验租约。
 */
package com.learnfrombug.backend.service.job;
