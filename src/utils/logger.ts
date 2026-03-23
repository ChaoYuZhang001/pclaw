import winston from 'winston'
import path from 'path'

const logDir = process.env.LOG_DIR || path.join(__dirname, '../../logs')

const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.combine(
    winston.format.timestamp({
      format: 'YYYY-MM-DD HH:mm:ss'
    }),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),
  defaultMeta: {
    service: 'pclaw'
  },
  transports: [
    // 控制台输出
    new winston.transports.Console({
      format: winston.format.combine(
        winston.format.colorize(),
        winston.format.printf(({ level, message, timestamp, ...meta }) => {
          return `${timestamp} [${level}]: ${message} ${
            Object.keys(meta).length ? JSON.stringify(meta, null, 2) : ''
          }`
        })
      )
    }),

    // 文件输出 - 所有日志
    new winston.transports.File({
      filename: path.join(logDir, 'pclaw.log'),
      maxsize: 100 * 1024 * 1024, // 100MB
      maxFiles: 30
    }),

    // 文件输出 - 错误日志
    new winston.transports.File({
      filename: path.join(logDir, 'error.log'),
      level: 'error',
      maxsize: 50 * 1024 * 1024, // 50MB
      maxFiles: 10
    })
  ]
})

export default logger
