import express from 'express'
import { createGateway } from '@oclaw/gateway'
import { loadConfig } from '@oclaw/core'
import * as dotenv from 'dotenv'
import { logger } from './utils/logger'
import { initializeExtensions } from './extensions'
import { initializeSkills } from './skills'
import { initializeAgents } from './agents'
import { initializeJobs } from './jobs'
import { registerMiddleware } from './middleware'
import { registerRoutes } from './routes'

// 加载环境变量
dotenv.config()

const app = express()
const PORT = process.env.PORT || 8080

async function main() {
  try {
    logger.info('PClaw starting...')

    // 加载OpenClaw配置
    const config = loadConfig('./openclaw.yaml')

    // 注册中间件
    registerMiddleware(app)

    // 注册路由
    registerRoutes(app)

    // 初始化扩展
    await initializeExtensions(config)

    // 初始化技能
    await initializeSkills(config)

    // 初始化智能体
    await initializeAgents(config)

    // 创建Gateway
    const gateway = await createGateway(config)
    app.use('/gateway', gateway)

    // 初始化定时任务
    await initializeJobs(config)

    // 启动服务器
    app.listen(PORT, () => {
      logger.info(`PClaw server listening on port ${PORT}`)
      logger.info('✅ PClaw started successfully')
    })

    // 优雅关闭
    process.on('SIGTERM', gracefulShutdown)
    process.on('SIGINT', gracefulShutdown)

  } catch (error) {
    logger.error('Failed to start PClaw:', error)
    process.exit(1)
  }
}

async function gracefulShutdown(signal: string) {
  logger.info(`Received ${signal}, shutting down gracefully...`)

  try {
    // 停止定时任务
    await stopJobs()

    // 关闭数据库连接
    await closeDatabase()

    // 关闭Redis连接
    await closeRedis()

    logger.info('PClaw shutdown complete')
    process.exit(0)

  } catch (error) {
    logger.error('Error during shutdown:', error)
    process.exit(1)
  }
}

// 启动应用
main()
