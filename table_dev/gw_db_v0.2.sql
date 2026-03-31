-- ==========================================
-- [1. 스키마 생성]
-- ==========================================
CREATE SCHEMA IF NOT EXISTS gw_core;
CREATE SCHEMA IF NOT EXISTS gw_caps;
CREATE SCHEMA IF NOT EXISTS gw_erp_sync;

-- ==========================================
-- [2. 공통 및 직원 정보 (조직, 권한, 로그인)]
-- ==========================================
CREATE TABLE gw_core.department (
    dept_id VARCHAR(50) PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL,
    parent_dept_id VARCHAR(50), -- 조직도 트리 구조
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE gw_core.employee (
    emp_id VARCHAR(50) PRIMARY KEY, -- ERP 사번
    dept_id VARCHAR(50) NOT NULL,
    emp_name VARCHAR(100) NOT NULL,
    -- 로그인 및 인증 (기본 로그인 + M365)
    login_id VARCHAR(100) UNIQUE,
    password_hash VARCHAR(255),     -- 기본 로그인 비밀번호
    m365_account_id VARCHAR(150),   -- M365 SSO 연동 식별자
    -- 관리자 설정
    role_type VARCHAR(20) DEFAULT 'USER', -- ADMIN, USER
    theme_color VARCHAR(20) DEFAULT 'DEFAULT', -- 테마 설정
    hire_date DATE,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (dept_id) REFERENCES gw_core.department(dept_id)
);

-- 고용계약 서명 관리
CREATE TABLE gw_core.employment_contract (
    contract_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    contract_title VARCHAR(200) NOT NULL,
    file_id BIGINT, -- 서명할 계약서 원본
    is_signed BOOLEAN DEFAULT FALSE,
    signed_at TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [3. 소통/협업 및 캘린더 (게시판, 일정)]
-- ==========================================
CREATE TABLE gw_core.board_master (
    board_id VARCHAR(50) PRIMARY KEY,
    board_name VARCHAR(100) NOT NULL,
    board_type VARCHAR(20) NOT NULL -- NOTICE(공지사항), FREE(일반게시판) 등
);

CREATE TABLE gw_core.board_post (
    post_id BIGSERIAL PRIMARY KEY,
    board_id VARCHAR(50) NOT NULL,
    author_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT,
    view_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (board_id) REFERENCES gw_core.board_master(board_id),
    FOREIGN KEY (author_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.calendar_event (
    event_id BIGSERIAL PRIMARY KEY,
    event_type VARCHAR(20) NOT NULL, -- COMPANY(회사일정), DEPT(부서일정)
    target_dept_id VARCHAR(50),      -- 부서일정인 경우 부서ID
    creator_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [4. 전자결재 (양식, 결재선, 문서)]
-- ==========================================
CREATE TABLE gw_core.approval_form (
    form_id VARCHAR(50) PRIMARY KEY,
    form_name VARCHAR(100) NOT NULL,
    retention_months INT NOT NULL DEFAULT 60, -- 보존기간
    is_erp_sync BOOLEAN DEFAULT FALSE
);

-- 개인별 결재선 템플릿 (자주 쓰는 결재라인 저장)
CREATE TABLE gw_core.user_approval_line_template (
    template_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    template_name VARCHAR(100) NOT NULL,
    line_data JSONB NOT NULL, -- 저장된 결재선 배열 (유연성을 위해 JSONB 처리)
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.approval_doc (
    doc_id BIGSERIAL PRIMARY KEY,
    form_id VARCHAR(50) NOT NULL,
    drafter_id VARCHAR(50) NOT NULL,
    doc_status VARCHAR(20) NOT NULL, -- DRAFT, IN_PROGRESS, APPROVED, REJECTED
    title VARCHAR(255) NOT NULL,
    document_data JSONB, -- 비용신청, 휴가, 자산취득 등 가변 데이터
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    FOREIGN KEY (form_id) REFERENCES gw_core.approval_form(form_id),
    FOREIGN KEY (drafter_id) REFERENCES gw_core.employee(emp_id)
);

-- 문서별 실제 결재 라인 (누가, 언제, 결재했는가)
CREATE TABLE gw_core.approval_line (
    line_id BIGSERIAL PRIMARY KEY,
    doc_id BIGINT NOT NULL,
    approver_id VARCHAR(50) NOT NULL,
    step_seq INT NOT NULL, -- 1차, 2차, 3차 순서
    line_type VARCHAR(20) NOT NULL, -- APPROVER(결재), AGREER(합의), REFER(참조)
    status VARCHAR(20) DEFAULT 'PENDING', -- PENDING, APPROVED, REJECTED
    comment TEXT,
    processed_at TIMESTAMP,
    FOREIGN KEY (doc_id) REFERENCES gw_core.approval_doc(doc_id),
    FOREIGN KEY (approver_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [5. 근태 관리 (근무조, 스케줄, 연차, 출퇴근)]
-- ==========================================
-- 근무조 마스터
CREATE TABLE gw_core.work_shift (
    shift_id VARCHAR(50) PRIMARY KEY,
    shift_name VARCHAR(100) NOT NULL,
    start_time TIME NOT NULL, -- 09:00
    end_time TIME NOT NULL    -- 18:00
);

-- 직원별 근무 스케줄 (근무조 조회 및 근무시간 알림용)
CREATE TABLE gw_core.employee_schedule (
    schedule_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    target_date DATE NOT NULL,
    shift_id VARCHAR(50) NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (shift_id) REFERENCES gw_core.work_shift(shift_id)
);

-- 일일 근태 원장 (캡스 로그 기반으로 계산된 실 출퇴근)
CREATE TABLE gw_core.daily_attendance (
    attendance_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    target_date DATE NOT NULL,
    check_in_time TIMESTAMP,
    check_out_time TIMESTAMP,
    work_hours NUMERIC(5,2), -- 주 52시간 계산용 누적 시간
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.leave_balance (
    balance_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    base_year INT NOT NULL,
    total_days NUMERIC(5,2) NOT NULL,
    used_days NUMERIC(5,2) NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [6. 부가서비스 (알림, 만족도 조사, 법인카드)]
-- ==========================================
-- 어플 알림 & 결재 알림
CREATE TABLE gw_core.notification (
    noti_id BIGSERIAL PRIMARY KEY,
    target_emp_id VARCHAR(50) NOT NULL,
    noti_type VARCHAR(50) NOT NULL, -- APPROVAL, SYSTEM, ATTENDANCE 등
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (target_emp_id) REFERENCES gw_core.employee(emp_id)
);

-- 만족도 조사 마스터
CREATE TABLE gw_core.survey (
    survey_id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    end_date TIMESTAMP NOT NULL,
    creator_id VARCHAR(50) NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id)
);

-- 법인카드 사용내역 (ERP에서 읽어옴)
CREATE TABLE gw_core.corporate_card_usage (
    usage_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    card_number VARCHAR(50) NOT NULL,
    merchant_name VARCHAR(100) NOT NULL,
    amount NUMERIC(12,0) NOT NULL,
    approved_at TIMESTAMP NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [7. 공통 첨부파일 (다형성 구조)]
-- ==========================================
CREATE TABLE gw_core.attachment (
    file_id BIGSERIAL PRIMARY KEY,
    target_type VARCHAR(50) NOT NULL, -- 'APPROVAL', 'BOARD', 'CONTRACT' 등
    target_id BIGINT NOT NULL,        
    original_file_name VARCHAR(255) NOT NULL,
    saved_file_path VARCHAR(500) NOT NULL, 
    file_size BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- [8. 외부 연동 스키마 (캡스, ERP 미들웨어)]
-- ==========================================
CREATE TABLE gw_caps.caps_access_log (
    log_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    access_time TIMESTAMP NOT NULL,
    device_info VARCHAR(100),
    sync_status VARCHAR(10) DEFAULT 'N' 
);

CREATE TABLE gw_erp_sync.erp_interface_log (
    log_id BIGSERIAL PRIMARY KEY,
    interface_id VARCHAR(50) NOT NULL, 
    sync_type VARCHAR(10) NOT NULL,    
    status VARCHAR(10) NOT NULL,       
    request_payload JSONB,             
    error_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);