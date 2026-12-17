/**
 * 访问 jobs，预留就绪查询、任务领取和状态写回所需的 SQL。
 * SQL 随任务流程实现时使用 JdbcClient 编写。领取与写回的事务边界由服务层负责。
 */
package com.learnfrombug.backend.mapper.job;
