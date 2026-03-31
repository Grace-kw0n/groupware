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
-- [신규 1] 시스템 환경 설정 (M365 연동 키, 회사 기본설정 등 관리)
-- ==========================================
CREATE TABLE gw_core.system_config (
    config_key VARCHAR(100) PRIMARY KEY, -- 예: 'M365_TENANT_ID', 'M365_CLIENT_ID'
    config_group VARCHAR(50) NOT NULL,   -- 예: 'AUTH', 'SYSTEM', 'UI'
    config_value TEXT,                   -- 설정값 (Secret Key 등은 암호화 저장 권장)
    description VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- [신규 2] 법인카드 마스터 (ERP에서 Batch로 동기화됨)
-- ==========================================
CREATE TABLE gw_core.corporate_card (
    card_id BIGSERIAL PRIMARY KEY,
    card_number VARCHAR(50) UNIQUE NOT NULL, -- 마스킹된 카드번호 (예: 1234-56**-****-****)
    card_name VARCHAR(100) NOT NULL,         -- 카드 별칭 (예: 영업1팀 공용카드)
    owner_emp_id VARCHAR(50),                -- 소유자 사번 (공용카드일 경우 NULL 허용)
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP,                -- ERP 배치 마지막 동기화 시간
    FOREIGN KEY (owner_emp_id) REFERENCES gw_core.employee(emp_id)
);

-- 기존 법인카드 사용내역 테이블 수정 (카드 마스터와 연결)
-- (기존 테이블이 있다면 DROP 후 재생성 하거나 ALTER로 적용하세요)
DROP TABLE IF EXISTS gw_core.corporate_card_usage;
CREATE TABLE gw_core.corporate_card_usage (
    usage_id BIGSERIAL PRIMARY KEY,
    card_number VARCHAR(50) NOT NULL,        -- 카드 마스터 참조
    emp_id VARCHAR(50) NOT NULL,             -- 사용/청구 대상자
    merchant_name VARCHAR(100) NOT NULL,     -- 가맹점명
    amount NUMERIC(12,0) NOT NULL,           -- 결제 금액
    approved_at TIMESTAMP NOT NULL,          -- 승인 일시
    is_expensed BOOLEAN DEFAULT FALSE,       -- 결재(비용처리) 완료 여부
    doc_id BIGINT,                           -- 연결된 비용결재 문서 ID
    FOREIGN KEY (card_number) REFERENCES gw_core.corporate_card(card_number),
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [신규 3] 거래처 마스터 (ERP에서 Batch로 동기화됨 - 중복 검증용)
-- ==========================================
CREATE TABLE gw_core.partner_master (
    partner_id VARCHAR(50) PRIMARY KEY,      -- ERP 거래처 코드
    partner_name VARCHAR(100) NOT NULL,
    business_number VARCHAR(20),             -- 사업자등록번호 (중복 검증의 핵심 키)
    partner_type VARCHAR(20) NOT NULL,       -- VENDOR(매입처), CUSTOMER(매출처)
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

-- ==========================================
-- [신규 4] 소모품 마스터 (ERP에서 Batch로 동기화됨 - 중복 검증용)
-- ==========================================
CREATE TABLE gw_core.consumable_master (
    item_id VARCHAR(50) PRIMARY KEY,         -- ERP 품목 코드
    item_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),                    -- 분류 (예: 사무용품, 전산소모품)
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

-- ==========================================
-- [수정] 캘린더 기능 명확화 (공유 범위 지정)
-- ==========================================
DROP TABLE IF EXISTS gw_core.calendar_event;
CREATE TABLE gw_core.calendar_event (
    event_id BIGSERIAL PRIMARY KEY,
    creator_id VARCHAR(50) NOT NULL,
    event_type VARCHAR(20) NOT NULL,         -- COMPANY(전사), DEPT(부서), PERSONAL(개인)
    target_dept_id VARCHAR(50),              -- event_type이 DEPT일 때 노출될 부서 ID
    title VARCHAR(255) NOT NULL,
    description TEXT,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (target_dept_id) REFERENCES gw_core.department(dept_id)
);

-- ==========================================
-- [보완 1] employee 테이블 확장 (인사카드 기능)
-- (기존 테이블을 수정하는 ALTER 문, ERD 툴에 따라 기존 CREATE문에 직접 병합하셔도 됩니다)
-- ==========================================
ALTER TABLE gw_core.employee 
    ADD COLUMN position_name VARCHAR(50),  -- 직급 (예: 사원, 대리, 과장)
    ADD COLUMN duty_name VARCHAR(50),      -- 직책 (예: 팀장, 본부장)
    ADD COLUMN phone_number VARCHAR(20),   -- 휴대전화번호
    ADD COLUMN office_number VARCHAR(20);  -- 사내 내선번호

-- ==========================================
-- [보완 2] 연차 사용 이력 테이블 (휴가 결재 승인 시 INSERT)
-- ==========================================
CREATE TABLE gw_core.leave_usage_log (
    log_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    doc_id BIGINT NOT NULL,              -- 연결된 휴가신청서 결재문서 ID
    leave_type VARCHAR(20) NOT NULL,     -- ANNUAL(연차), HALF_AM(오전반차), HALF_PM(오후반차)
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    deducted_days NUMERIC(5,2) NOT NULL, -- 차감 일수 (예: 1.0, 0.5)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (doc_id) REFERENCES gw_core.approval_doc(doc_id)
);

-- ==========================================
-- [보완 3] 제증명 발급 대장 (보안/감사용)
-- ==========================================
CREATE TABLE gw_core.certificate_issue_log (
    issue_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    cert_type VARCHAR(20) NOT NULL,      -- PAYSLIP(급여), EMP(재직), CAREER(경력)
    issue_reason VARCHAR(255),           -- 발급 용도 (예: 은행 제출용)
    issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [보완 4] 결제계좌 마스터 (ERP Batch 동기화 - 중복 검증용)
-- ==========================================
CREATE TABLE gw_core.bank_account_master (
    account_id BIGSERIAL PRIMARY KEY,
    bank_name VARCHAR(50) NOT NULL,      -- 은행명
    account_number VARCHAR(100) NOT NULL UNIQUE, -- 계좌번호
    account_holder VARCHAR(100) NOT NULL,-- 예금주
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

-- ==========================================
-- [보완 5] 만족도 조사 질문 및 응답 (Survey 확장)
-- ==========================================
CREATE TABLE gw_core.survey_question (
    question_id BIGSERIAL PRIMARY KEY,
    survey_id BIGINT NOT NULL,
    question_text TEXT NOT NULL,
    question_type VARCHAR(20) NOT NULL,  -- MULTIPLE_CHOICE(객관식), ESSAY(주관식)
    sort_order INT DEFAULT 1,
    FOREIGN KEY (survey_id) REFERENCES gw_core.survey(survey_id)
);

CREATE TABLE gw_core.survey_response (
    response_id BIGSERIAL PRIMARY KEY,
    question_id BIGINT NOT NULL,
    emp_id VARCHAR(50) NOT NULL,
    answer_text TEXT,                    -- 주관식 응답 또는 객관식 선택 번호
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES gw_core.survey_question(question_id),
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

-- ==========================================
-- [보완 6] 게시판 댓글 
-- ==========================================
CREATE TABLE gw_core.board_comment (
    comment_id BIGSERIAL PRIMARY KEY,
    post_id BIGINT NOT NULL,
    author_id VARCHAR(50) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES gw_core.board_post(post_id),
    FOREIGN KEY (author_id) REFERENCES gw_core.employee(emp_id)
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