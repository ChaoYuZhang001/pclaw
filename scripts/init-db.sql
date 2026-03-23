-- PClaw 数据库初始化脚本

-- 患者表
CREATE TABLE IF NOT EXISTS patients (
  patient_id VARCHAR(50) PRIMARY KEY,
  name_encrypted TEXT,
  gender VARCHAR(10),
  birth_date DATE,
  age INTEGER,
  phone_encrypted TEXT,
  address_encrypted TEXT,
  insurance_type VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 病历记录表
CREATE TABLE IF NOT EXISTS medical_records (
  record_id VARCHAR(50) PRIMARY KEY,
  patient_id VARCHAR(50) REFERENCES patients(patient_id),
  visit_date TIMESTAMP,
  department VARCHAR(100),
  doctor_id VARCHAR(50),
  chief_complaint TEXT,
  present_illness TEXT,
  past_history TEXT,
  physical_exam TEXT,
  diagnosis TEXT,
  treatment TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 处方表
CREATE TABLE IF NOT EXISTS prescriptions (
  prescription_id VARCHAR(50) PRIMARY KEY,
  record_id VARCHAR(50) REFERENCES medical_records(record_id),
  drug_name VARCHAR(200),
  dosage VARCHAR(100),
  frequency VARCHAR(50),
  duration VARCHAR(50),
  doctor_id VARCHAR(50),
  create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 病理扫描表
CREATE TABLE IF NOT EXISTS pathology_scans (
  scan_id VARCHAR(50) PRIMARY KEY,
  patient_id VARCHAR(50) REFERENCES patients(patient_id),
  image_path TEXT,
  thumbnail_url TEXT,
  scan_time TIMESTAMP,
  ai_diagnosis_id VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- AI诊断结果表
CREATE TABLE IF NOT EXISTS ai_diagnoses (
  diagnosis_id VARCHAR(50) PRIMARY KEY,
  scan_id VARCHAR(50) REFERENCES pathology_scans(scan_id),
  disease_type VARCHAR(200),
  confidence DECIMAL(5,2),
  regions JSONB,
  model_name VARCHAR(100),
  report_path TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 会话表
CREATE TABLE IF NOT EXISTS conversations (
  conversation_id VARCHAR(50) PRIMARY KEY,
  user_id VARCHAR(50),
  user_type VARCHAR(20),
  skill_name VARCHAR(50),
  agent_name VARCHAR(50),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 消息表
CREATE TABLE IF NOT EXISTS messages (
  message_id VARCHAR(50) PRIMARY KEY,
  conversation_id VARCHAR(50) REFERENCES conversations(conversation_id),
  role VARCHAR(20),
  content TEXT,
  tools_used JSONB,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 审计日志表
CREATE TABLE IF NOT EXISTS audit_logs (
  log_id SERIAL PRIMARY KEY,
  user_id VARCHAR(50),
  user_type VARCHAR(20),
  action VARCHAR(100),
  resource_type VARCHAR(50),
  resource_id VARCHAR(50),
  ip_address VARCHAR(45),
  user_agent TEXT,
  status VARCHAR(20),
  details JSONB,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 知识库表
CREATE TABLE IF NOT EXISTS knowledge_base (
  knowledge_id VARCHAR(50) PRIMARY KEY,
  type VARCHAR(50),
  title TEXT,
  content TEXT,
  metadata JSONB,
  embedding VECTOR(1536),
  source_url TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 药品库表
CREATE TABLE IF NOT EXISTS drugs (
  drug_id VARCHAR(50) PRIMARY KEY,
  generic_name VARCHAR(200),
  brand_name VARCHAR(200),
  category VARCHAR(100),
  description TEXT,
  indications TEXT,
  contraindications TEXT,
  side_effects TEXT,
  dosage_forms JSONB,
  interactions JSONB,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_patients_id ON patients(patient_id);
CREATE INDEX IF NOT EXISTS idx_medical_records_patient_id ON medical_records(patient_id);
CREATE INDEX IF NOT EXISTS idx_medical_records_visit_date ON medical_records(visit_date);
CREATE INDEX IF NOT EXISTS idx_prescriptions_record_id ON prescriptions(record_id);
CREATE INDEX IF NOT EXISTS idx_pathology_scans_patient_id ON pathology_scans(patient_id);
CREATE INDEX IF NOT EXISTS idx_ai_diagnoses_scan_id ON ai_diagnoses(scan_id);
CREATE INDEX IF NOT EXISTS idx_conversations_user_id ON conversations(user_id);
CREATE INDEX IF NOT EXISTS idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at ON audit_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_knowledge_base_type ON knowledge_base(type);
CREATE INDEX IF NOT EXISTS idx_knowledge_base_embedding ON knowledge_base USING ivfflat(embedding vector_cosine_ops);

-- 创建更新时间触发器
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_patients_updated_at BEFORE UPDATE ON patients
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_medical_records_updated_at BEFORE UPDATE ON medical_records
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_conversations_updated_at BEFORE UPDATE ON conversations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 插入初始数据
INSERT INTO drugs (drug_id, generic_name, brand_name, category, description)
VALUES 
  ('D001', 'Aspirin', '阿司匹林', '抗血小板药', '用于预防血栓形成'),
  ('D002', 'Metoprolol', '美托洛尔', 'β受体阻滞剂', '用于高血压、心绞痛'),
  ('D003', 'Valsartan', '缬沙坦', 'ARB类降压药', '用于高血压，有肾脏保护作用')
ON CONFLICT DO NOTHING;
