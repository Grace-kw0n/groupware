-- 1. 스키마 생성 (논리적 분리)
CREATE SCHEMA IF NOT EXISTS gw_core;
CREATE SCHEMA IF NOT EXISTS gw_caps;
CREATE SCHEMA IF NOT EXISTS gw_erp_sync;

-- ==========================================
-- [gw_core] 핵심 그룹웨어 스키마
-- ==========================================

-- 부서 정보 (조직도 관리)
CREATE TABLE gw_core.department (
    dept_id VARCHAR(50) PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL,
    parent_dept_id VARCHAR(50),
    FOREIGN KEY (parent_dept_id) REFERENCES gw_core.department(dept_id)
);

-- 직원 정보 (인사카드 및 계정)
CREATE TABLE gw_core.employee (
    emp_id VARCHAR(50) PRIMARY KEY,
    dept_id VARCHAR(50) NOT NULL,
    emp_name VARCHAR(100) NOT NULL,
    m365_email VARCHAR(150),
    role_type VARCHAR(20) NOT NULL, -- ADMIN, USER
    hire_date DATE,
    FOREIGN KEY (dept_id) REFERENCES gw_core.department(dept_id)
);

-- 연차 잔여 관리
CREATE TABLE gw_core.leave_balance (
    balance_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    base_year INT NOT NULL,
    total_days NUMERIC(5,2) NOT NULL,
    used_days NUMERIC(5,2) NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

-- 결재 양식 마스터 (동적 폼 관리)
CREATE TABLE gw_core.approval_form (
    form_id VARCHAR(50) PRIMARY KEY,
    form_name VARCHAR(100) NOT NULL,
    retention_months INT NOT NULL, -- 보존기간(개월)
    is_erp_sync BOOLEAN NOT NULL DEFAULT FALSE
);

-- 결재 문서 마스터 (트랜잭션 데이터)
CREATE TABLE gw_core.approval_doc (
    doc_id BIGSERIAL PRIMARY KEY,
    form_id VARCHAR(50) NOT NULL,
    drafter_id VARCHAR(50) NOT NULL,
    doc_status VARCHAR(20) NOT NULL, -- DRAFT, IN_PROGRESS, APPROVED, REJECTED
    document_data JSONB,             -- 양식별 본문 데이터 (JSON 포맷 저장)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (form_id) REFERENCES gw_core.approval_form(form_id),
    FOREIGN KEY (drafter_id) REFERENCES gw_core.employee(emp_id)
);

-- 📁 통합 첨부파일 마스터 (신규 추가)
-- 전자결재뿐만 아니라 게시판, 공지사항 등에서도 공용으로 사용 가능한 구조
CREATE TABLE gw_core.attachment (
    file_id BIGSERIAL PRIMARY KEY,
    target_type VARCHAR(50) NOT NULL, -- 참조 대상 종류 (예: 'APPROVAL', 'BOARD', 'NOTICE')
    target_id BIGINT NOT NULL,        -- 참조 대상의 PK (예: doc_id)
    original_file_name VARCHAR(255) NOT NULL,
    saved_file_path VARCHAR(500) NOT NULL, -- 클라우드 스토리지(Azure Blob 등) 경로 또는 서버 경로
    file_size BIGINT NOT NULL,             -- 파일 크기 (Byte)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ==========================================
-- [gw_caps] 캡스 근태 수집 전용 스키마
-- ==========================================

-- 캡스 원시 로그 (보안을 위해 외부 INSERT 전용으로 격리)
CREATE TABLE gw_caps.caps_access_log (
    log_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    access_time TIMESTAMP NOT NULL,
    device_info VARCHAR(100),
    sync_status VARCHAR(10) DEFAULT 'N' -- N: 미동기화, Y: 그룹웨어 근태 원장 반영 완료
);


-- ==========================================
-- [gw_erp_sync] ERP 미들웨어 및 로깅 스키마
-- ==========================================

-- ERP 연동/인터페이스 로그 (Batch & API)
CREATE TABLE gw_erp_sync.erp_interface_log (
    log_id BIGSERIAL PRIMARY KEY,
    interface_id VARCHAR(50) NOT NULL, -- 연동 항목 (예: SYNC_DEPT, APPROVE_EXPENSE)
    sync_type VARCHAR(10) NOT NULL,    -- BATCH, API
    status VARCHAR(10) NOT NULL,       -- SUCCESS, FAIL
    request_payload JSONB,             -- 요청 데이터 백업용
    error_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);