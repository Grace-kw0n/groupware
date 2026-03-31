CREATE SCHEMA IF NOT EXISTS gw_core;
CREATE SCHEMA IF NOT EXISTS gw_caps;
CREATE SCHEMA IF NOT EXISTS gw_erp_sync;

CREATE TABLE gw_core.department (
    dept_id VARCHAR(50) PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL,
    parent_dept_id VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE, -- [추가] 부서 통폐합 시 데이터 보존을 위한 활성 상태값 -JY
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
--ALTER에서 추가된 컬럼 이동 -JY
CREATE TABLE gw_core.employee (
    emp_id VARCHAR(50) PRIMARY KEY,
    dept_id VARCHAR(50) NOT NULL,
    emp_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL, -- [추가] 공식 이메일 주소 (알림 및 연동 필수) -JY
    login_id VARCHAR(100) UNIQUE,
    password_hash VARCHAR(255),
    sso_provider VARCHAR(20) DEFAULT 'NONE', -- [추가] 'NONE', 'M365' 등 구분 -JY
    sso_identifier VARCHAR(150) UNIQUE,      -- [추가] M365 내부 고유 식별자(sub) -JY
    m365_account_id VARCHAR(150),
    role_type VARCHAR(20) DEFAULT 'USER',
    theme_color VARCHAR(20) DEFAULT 'DEFAULT',
    timezone VARCHAR(50) DEFAULT 'UTC', -- [추가] 글로벌 협업 및 일정 관리를 위한 타임존 -JY
    hire_date DATE,
    resignation_date DATE, -- [추가] 퇴사일 관리 (통계 및 보안 감사용) -JY
    position_name VARCHAR(50),  
    duty_name VARCHAR(50),      
    phone_number VARCHAR(20),   
    office_number VARCHAR(20),
    profile_image_path VARCHAR(500), -- [추가] 프로필 사진 경로 -JY
    failed_login_count INT DEFAULT 0, -- [추가] 보안: 로그인 실패 횟수 제한용 -JY 
    last_login_at TIMESTAMPTZ, -- [추가] 마지막 접속 시간 추적 -JY
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP, -- [추가] 정보 수정 시간 추적 -JY
    updated_by VARCHAR(50), -- [추가] 정보 수정한 담당자 기록 -JY
    status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (dept_id) REFERENCES gw_core.department(dept_id)
);

CREATE TABLE gw_core.employment_contract (
    contract_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    contract_title VARCHAR(200) NOT NULL,
    file_id BIGINT,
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
    board_type VARCHAR(20) NOT NULL
);

CREATE TABLE gw_core.board_post (
    post_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    board_id VARCHAR(50) NOT NULL,
    author_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT,
    view_count INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (board_id) REFERENCES gw_core.board_master(board_id),
    FOREIGN KEY (author_id) REFERENCES gw_core.employee(emp_id)
);

-- [수정] 중복으로 들어가서 Foreign Key 없는 테이블 주석 처리 -JY
-- CREATE TABLE gw_core.calendar_event (
--     event_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
--     event_type VARCHAR(20) NOT NULL,
--     target_dept_id VARCHAR(50),
--     creator_id VARCHAR(50) NOT NULL,
--     title VARCHAR(255) NOT NULL,
--     description TEXT,
--     start_time TIMESTAMPTZ NOT NULL,
--     end_time TIMESTAMPTZ NOT NULL,
--     FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id)
-- );
DROP TABLE IF EXISTS gw_core.calendar_event;
CREATE TABLE gw_core.calendar_event (
    event_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    creator_id VARCHAR(50) NOT NULL,
    event_type VARCHAR(20) NOT NULL,         
    target_dept_id VARCHAR(50),              
    title VARCHAR(255) NOT NULL,
    description TEXT,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (target_dept_id) REFERENCES gw_core.department(dept_id)
);

CREATE TABLE gw_core.approval_form (
    form_id VARCHAR(50) PRIMARY KEY,
    form_name VARCHAR(100) NOT NULL,
    retention_months INT NOT NULL DEFAULT 60,
    is_erp_sync BOOLEAN DEFAULT FALSE
);

CREATE TABLE gw_core.user_approval_line_template (
    template_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    template_name VARCHAR(100) NOT NULL,
    line_data JSONB NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);
CREATE TYPE gw_core.doc_status AS ENUM ('DRAFT', 'PENDING', 'APPROVED', 'REJECTED', 'RECALLED'); -- [추가] 상태값의 일관성을 위해 Enum 타입으로 변경 -JY

CREATE TABLE gw_core.approval_doc (
    doc_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    form_id VARCHAR(50) NOT NULL,
    drafter_id VARCHAR(50) NOT NULL,
    doc_status gw_core.doc_status NOT NULL, -- [수정] Enum 타입으로 변경 -JY
    title VARCHAR(255) NOT NULL,
    document_data JSONB,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    FOREIGN KEY (form_id) REFERENCES gw_core.approval_form(form_id),
    FOREIGN KEY (drafter_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.approval_line (
    line_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    doc_id BIGINT NOT NULL,
    approver_id VARCHAR(50) NOT NULL,
    step_seq INT NOT NULL,
    line_type VARCHAR(20) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING',
    comment TEXT,
    processed_at TIMESTAMP,
    FOREIGN KEY (doc_id) REFERENCES gw_core.approval_doc(doc_id),
    FOREIGN KEY (approver_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.work_shift (
    shift_id VARCHAR(50) PRIMARY KEY,
    shift_name VARCHAR(100) NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL
);

CREATE TABLE gw_core.employee_schedule (
    schedule_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    target_date DATE NOT NULL,
    shift_id VARCHAR(50) NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (shift_id) REFERENCES gw_core.work_shift(shift_id)
);

CREATE TABLE gw_core.daily_attendance (
    attendance_id BIGINT GENERATED ALWAYS AS IDENTITY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    target_date DATE NOT NULL,
    check_in_time TIMESTAMPTZ, -- [수정] 글로벌 협업을 위해 Timezone 포함 타입으로 변경 -JY
    check_out_time TIMESTAMPTZ,-- [수정] 글로벌 협업을 위해 Timezone 포함 타입으로 변경 -JY
    work_hours NUMERIC(5,2),
    work_type VARCHAR(20) DEFAULT 'OFFICE', -- [추가] 재택, 외근 등 근무 형태 구분을 위해 추가 -JY
    ip_address INET, -- [추가] 보안 및 부정 출퇴근 방지를 위해 접속 IP 저장 -JY
    PRIMARY KEY (attendance_id, target_date), -- [알림] 파티션 키는 반드시 PK에 포함되어야 함 -JY
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);
-- 파티션 예시 (2026년 3월 데이터)
CREATE TABLE gw_core.attendance_y2026m03 PARTITION OF gw_core.daily_attendance
    FOR VALUES FROM ('2026-03-01') TO ('2026-04-01'); -- [추가] 월별 파티션 관리를 통해 대용량 데이터 쿼리 속도 최적화 -JY

CREATE TABLE gw_core.leave_balance (
    balance_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    base_year INT NOT NULL,
    total_days NUMERIC(5,2) NOT NULL,
    used_days NUMERIC(5,2) NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.notification (
    noti_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    target_emp_id VARCHAR(50) NOT NULL,
    noti_type VARCHAR(50) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (target_emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.survey (
    survey_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    title VARCHAR(255) NOT NULL,
    end_date TIMESTAMPTZ NOT NULL,
    creator_id VARCHAR(50) NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id)
);
--아래에서 다시 생성해서 주석 처리 -JY
-- CREATE TABLE gw_core.corporate_card_usage (
--     usage_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
--     emp_id VARCHAR(50) NOT NULL,
--     card_number VARCHAR(50) NOT NULL,
--     merchant_name VARCHAR(100) NOT NULL,
--     amount NUMERIC(12,0) NOT NULL,
--     approved_at TIMESTAMPTZ NOT NULL,
--     FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
-- );

CREATE TABLE gw_core.attachment (
    file_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    target_type VARCHAR(50) NOT NULL,
    target_id VARCHAR(50) NOT NULL,   -- [수정] 모든 테이블의 PK 형식을 수용하기 위해 VARCHAR로 변경 -JY
    original_file_name VARCHAR(255) NOT NULL,
    saved_file_path VARCHAR(500) NOT NULL, 
    file_size BIGINT NOT NULL,
    mime_type VARCHAR(100),           -- [추가] 브라우저에서 파일 미리보기 처리를 위해 필수 -JY
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(50)            -- [추가] 누가 업로드했는지 추적 (보안 감사용) -JY
);

CREATE TABLE gw_core.system_config (
    config_key VARCHAR(100) PRIMARY KEY, 
    config_group VARCHAR(50) NOT NULL,   
    config_value TEXT,                   
    description VARCHAR(255),
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE gw_core.corporate_card (
    card_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    card_number VARCHAR(50) UNIQUE NOT NULL, 
    card_name VARCHAR(100) NOT NULL,         
    owner_emp_id VARCHAR(50),                
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP,                
    FOREIGN KEY (owner_emp_id) REFERENCES gw_core.employee(emp_id)
);

DROP TABLE IF EXISTS gw_core.corporate_card_usage;
CREATE TABLE gw_core.corporate_card_usage (
    usage_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    card_number VARCHAR(50) NOT NULL,        
    emp_id VARCHAR(50) NOT NULL,             
    merchant_name VARCHAR(100) NOT NULL,     
    amount NUMERIC(12,0) NOT NULL,           
    approved_at TIMESTAMPTZ NOT NULL,          
    is_expensed BOOLEAN DEFAULT FALSE,       
    doc_id BIGINT,                           
    FOREIGN KEY (card_number) REFERENCES gw_core.corporate_card(card_number),
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (doc_id) REFERENCES gw_core.approval_doc(doc_id) /* FK추가 -JY */
);
-- ==========================================
--  거래처 마스터 (ERP에서 Batch로 동기화됨 - 중복 검증용)
-- ==========================================
CREATE TABLE gw_core.partner_master (
    partner_id VARCHAR(50) PRIMARY KEY,      
    partner_name VARCHAR(100) NOT NULL,
    business_number VARCHAR(20),             
    partner_type VARCHAR(20) NOT NULL,       
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);
-- ==========================================
-- 소모품 마스터 (ERP에서 Batch로 동기화됨 - 중복 검증용)
-- ==========================================

CREATE TABLE gw_core.consumable_master (
    item_id VARCHAR(50) PRIMARY KEY,         
    item_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),                    
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

-- 추가 컬럼 CREATE TABLE로 이동 후 주석 처리 -JY
-- ALTER TABLE gw_core.employee 
--     ADD COLUMN position_name VARCHAR(50),  
--     ADD COLUMN duty_name VARCHAR(50),      
--     ADD COLUMN phone_number VARCHAR(20),   
--     ADD COLUMN office_number VARCHAR(20);  

CREATE TABLE gw_core.leave_usage_log (
    log_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    doc_id BIGINT NOT NULL,              
    leave_type VARCHAR(20) NOT NULL,     
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    deducted_days NUMERIC(5,2) NOT NULL, 
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (doc_id) REFERENCES gw_core.approval_doc(doc_id)
);

CREATE TABLE gw_core.certificate_issue_log (
    issue_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    cert_type VARCHAR(20) NOT NULL,      
    issue_reason VARCHAR(255),           
    issued_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.bank_account_master (
    account_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    bank_name VARCHAR(50) NOT NULL,      
    account_number VARCHAR(100) NOT NULL UNIQUE, 
    account_holder VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

CREATE TABLE gw_core.survey_question (
    question_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    survey_id BIGINT NOT NULL,
    question_text TEXT NOT NULL,
    question_type VARCHAR(20) NOT NULL,  
    sort_order INT DEFAULT 1,
    FOREIGN KEY (survey_id) REFERENCES gw_core.survey(survey_id)
);

CREATE TABLE gw_core.survey_response (
    response_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    question_id BIGINT NOT NULL,
    emp_id VARCHAR(50) NOT NULL,
    answer_text TEXT,                    
    submitted_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES gw_core.survey_question(question_id),
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.board_comment (
    comment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    post_id BIGINT NOT NULL,
    author_id VARCHAR(50) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES gw_core.board_post(post_id),
    FOREIGN KEY (author_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_caps.caps_access_log (
    log_id BIGINT GENERATED ALWAYS AS IDENTITY  /* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    emp_id VARCHAR(50) NOT NULL,
    access_time TIMESTAMPTZ NOT NULL, -- [수정] 글로벌 협업을 위해 Timezone 포함 타입으로 변경 -JY
    device_info VARCHAR(100),
    sync_status VARCHAR(10) DEFAULT 'N',
    PRIMARY KEY (log_id, access_time), -- [알림] 파티션 키는 반드시 PK에 포함되어야 함 -JY
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id) /* FK추가 -JY */
) PARTITION BY RANGE (access_time); -- [수정] 대규모 로그 데이터를 효율적으로 관리하기 위해 시간 기반 파티셔닝 적용 -JY

-- [추가] 인덱스 최적화: PK 외에 log_id 단독 조회를 위한 로컬 인덱스 추가 -JY
CREATE INDEX idx_caps_log_id_local ON gw_caps.caps_access_log (log_id);

-- 해당 테이블들은 파티셔닝(Partitioning) 되어 있으므로 autovacuum 설정을 적절히 튜닝하는 것이 필요합니다.
-- PostgreSQL 18.1에서는 **삽입이 많은 로그 테이블(high-insert log tables)**의 경우 정리 과정에서 발생할 수 있는 **강한 락(lock)**을 방지하기 위해 vacuum_truncate = off 설정을 적용할 수 있습니다. -JY

CREATE TABLE gw_erp_sync.erp_interface_log (
    log_id BIGINT GENERATED ALWAYS AS IDENTITY/* [수정] BIGSERIAL에서 IDENTITY로 변경 방식을 권장함에 따라 반영 -JY */,
    interface_id VARCHAR(50) NOT NULL, 
    sync_type VARCHAR(10) NOT NULL,    
    status VARCHAR(10) NOT NULL,       
    request_payload JSONB,             
    error_message TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP, -- [수정] 글로벌 협업을 위해 Timezone 포함 타입으로 변경 -JY
    PRIMARY KEY (log_id, created_at)
) PARTITION BY RANGE (created_at); -- [수정] ERP 연동 로그의 보관 주기 관리를 용이하게 하기 위해 파티셔닝 적용 -JY

-- ==========================================
-- [개선 1 & 2 & 4] 테이블 구조 보완 (ALTER TABLE) - RY
-- ==========================================

-- 결재 문서에 사용자 친화적 문서번호 추가 및 업데이트 일자 추가
ALTER TABLE gw_core.approval_doc 
    ADD COLUMN doc_number VARCHAR(100) UNIQUE, -- 예: EXP-2024-0001
    ADD COLUMN updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP;

-- 직원, 부서 테이블 업데이트 일자 추가
ALTER TABLE gw_core.employee ADD COLUMN updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE gw_core.department ADD COLUMN updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP;

-- 게시판 논리적 삭제(Soft Delete) 지원 및 업데이트 일자 추가
ALTER TABLE gw_core.board_post 
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE gw_core.board_comment 
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP;


-- ==========================================
-- [개선 3] 성능 최적화를 위한 Foreign Key 인덱스 생성 - RY
-- (PostgreSQL의 FK에 대한 인덱스 생성 / 서능을 위한 옵션이기 때문에, 어플리케이션단 개발 시 제외해도 무방)
-- ==========================================

-- 조직/인사 인덱스
CREATE INDEX idx_emp_dept_id ON gw_core.employee(dept_id);
CREATE INDEX idx_dept_parent_id ON gw_core.department(parent_dept_id);

-- 전자결재 인덱스 (조회 성능 핵심)
CREATE INDEX idx_doc_drafter_id ON gw_core.approval_doc(drafter_id);
CREATE INDEX idx_doc_form_id ON gw_core.approval_doc(form_id);
CREATE INDEX idx_line_doc_id ON gw_core.approval_line(doc_id);
CREATE INDEX idx_line_approver_id ON gw_core.approval_line(approver_id);

-- 게시판 인덱스
CREATE INDEX idx_post_board_id ON gw_core.board_post(board_id);
CREATE INDEX idx_post_author_id ON gw_core.board_post(author_id);
CREATE INDEX idx_comment_post_id ON gw_core.board_comment(post_id);

-- 캘린더/근태 인덱스
CREATE INDEX idx_calendar_creator ON gw_core.calendar_event(creator_id);
CREATE INDEX idx_attendance_emp_date ON gw_core.daily_attendance(emp_id, target_date);
CREATE INDEX idx_schedule_emp_date ON gw_core.employee_schedule(emp_id, target_date);

-- 공통 첨부파일 다형성 인덱스 (target_type, target_id 복합 인덱스)
CREATE INDEX idx_attachment_target ON gw_core.attachment(target_type, target_id);

--v0.7 TIMESTAMP->  TIMESTAMPTZ로 통일 - JY