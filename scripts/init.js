#!/usr/bin/env node

import { Pool } from 'pg'
import fs from 'fs'
import path from 'path'
import * as dotenv from 'dotenv'

dotenv.config()

async function init() {
  console.log('🚀 PClaw 初始化开始...\n')

  try {
    // 1. 创建必要的目录
    console.log('📁 创建目录结构...')
    const dirs = [
      'logs',
      'certs',
      'temp',
      'data',
      'backups'
    ]

    for (const dir of dirs) {
      const dirPath = path.join(process.cwd(), dir)
      if (!fs.existsSync(dirPath)) {
        fs.mkdirSync(dirPath, { recursive: true })
        console.log(`  ✓ 创建目录: ${dir}`)
      }
    }

    // 2. 创建.env文件
    console.log('\n📝 配置环境变量...')
    const envPath = path.join(process.cwd(), '.env')
    if (!fs.existsSync(envPath)) {
      fs.copyFileSync(
        path.join(process.cwd(), '.env.example'),
        envPath
      )
      console.log('  ✓ 创建 .env 文件')
    }

    // 3. 初始化数据库
    console.log('\n🗄️ 初始化数据库...')
    const pool = new Pool({
      host: process.env.DB_HOST || 'localhost',
      port: parseInt(process.env.DB_PORT || '5432'),
      database: process.env.DB_DATABASE || 'postgres',
      user: process.env.DB_USERNAME || 'postgres',
      password: process.env.DB_PASSWORD || 'postgres'
    })

    try {
      await pool.connect()
      console.log('  ✓ 数据库连接成功')

      // 创建数据库
      await pool.query(`CREATE DATABASE ${process.env.DB_DATABASE || 'pclaw_db'}`)
      console.log(`  ✓ 创建数据库: ${process.env.DB_DATABASE || 'pclaw_db'}`)

      // 创建表
      const schema = fs.readFileSync(
        path.join(__dirname, '../scripts/init-db.sql'),
        'utf8'
      )
      await pool.query(schema)
      console.log('  ✓ 创建数据库表')

    } catch (error) {
      console.log('  ⚠️  数据库可能已存在，跳过初始化')
    } finally {
      await pool.end()
    }

    // 4. 生成示例配置
    console.log('\n⚙️  生成配置文件...')
    const configExample = {
      his: {
        enabled: false,
        host: 'his.hospital.com',
        port: 5432
      },
      aiDiagnosis: {
        enabled: false,
        baseUrl: 'http://ai-diagnosis-system.com/api'
      }
    }

    const configPath = path.join(process.cwd(), 'config/example.json')
    fs.writeFileSync(configPath, JSON.stringify(configExample, null, 2))
    console.log('  ✓ 创建配置示例: config/example.json')

    // 5. 完成提示
    console.log('\n✅ PClaw 初始化完成！\n')
    console.log('下一步：')
    console.log('  1. 编辑 .env 文件，填入配置信息')
    console.log('  2. 运行 npm run dev 启动开发服务器')
    console.log('  3. 访问 http://localhost:8080 查看API文档\n')
    console.log('📚 更多信息请查看 README.md\n')

  } catch (error) {
    console.error('\n❌ 初始化失败:', error)
    process.exit(1)
  }
}

init()
