CREATE SCHEMA IF NOT EXISTS gw_core;
CREATE SCHEMA IF NOT EXISTS gw_caps;
CREATE SCHEMA IF NOT EXISTS gw_erp_sync;

CREATE TABLE gw_core.department (
    dept_id VARCHAR(50) PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL,
    parent_dept_id VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE gw_core.employee (
    emp_id VARCHAR(50) PRIMARY KEY,
    dept_id VARCHAR(50) NOT NULL,
    emp_name VARCHAR(100) NOT NULL,
    login_id VARCHAR(100) UNIQUE,
    password_hash VARCHAR(255),
    m365_account_id VARCHAR(150),
    role_type VARCHAR(20) DEFAULT 'USER',
    theme_color VARCHAR(20) DEFAULT 'DEFAULT',
    hire_date DATE,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    FOREIGN KEY (dept_id) REFERENCES gw_core.department(dept_id)
);

CREATE TABLE gw_core.employment_contract (
    contract_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    contract_title VARCHAR(200) NOT NULL,
    file_id BIGINT,
    is_signed BOOLEAN DEFAULT FALSE,
    signed_at TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.board_master (
    board_id VARCHAR(50) PRIMARY KEY,
    board_name VARCHAR(100) NOT NULL,
    board_type VARCHAR(20) NOT NULL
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
    event_type VARCHAR(20) NOT NULL,
    target_dept_id VARCHAR(50),
    creator_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.approval_form (
    form_id VARCHAR(50) PRIMARY KEY,
    form_name VARCHAR(100) NOT NULL,
    retention_months INT NOT NULL DEFAULT 60,
    is_erp_sync BOOLEAN DEFAULT FALSE
);

CREATE TABLE gw_core.user_approval_line_template (
    template_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    template_name VARCHAR(100) NOT NULL,
    line_data JSONB NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.approval_doc (
    doc_id BIGSERIAL PRIMARY KEY,
    form_id VARCHAR(50) NOT NULL,
    drafter_id VARCHAR(50) NOT NULL,
    doc_status VARCHAR(20) NOT NULL,
    title VARCHAR(255) NOT NULL,
    document_data JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    FOREIGN KEY (form_id) REFERENCES gw_core.approval_form(form_id),
    FOREIGN KEY (drafter_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.approval_line (
    line_id BIGSERIAL PRIMARY KEY,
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
    schedule_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    target_date DATE NOT NULL,
    shift_id VARCHAR(50) NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (shift_id) REFERENCES gw_core.work_shift(shift_id)
);

CREATE TABLE gw_core.daily_attendance (
    attendance_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    target_date DATE NOT NULL,
    check_in_time TIMESTAMP,
    check_out_time TIMESTAMP,
    work_hours NUMERIC(5,2),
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

CREATE TABLE gw_core.notification (
    noti_id BIGSERIAL PRIMARY KEY,
    target_emp_id VARCHAR(50) NOT NULL,
    noti_type VARCHAR(50) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (target_emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.survey (
    survey_id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    end_date TIMESTAMP NOT NULL,
    creator_id VARCHAR(50) NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.corporate_card_usage (
    usage_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    card_number VARCHAR(50) NOT NULL,
    merchant_name VARCHAR(100) NOT NULL,
    amount NUMERIC(12,0) NOT NULL,
    approved_at TIMESTAMP NOT NULL,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.attachment (
    file_id BIGSERIAL PRIMARY KEY,
    target_type VARCHAR(50) NOT NULL,
    target_id BIGINT NOT NULL,        
    original_file_name VARCHAR(255) NOT NULL,
    saved_file_path VARCHAR(500) NOT NULL, 
    file_size BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE gw_core.system_config (
    config_key VARCHAR(100) PRIMARY KEY, 
    config_group VARCHAR(50) NOT NULL,   
    config_value TEXT,                   
    description VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE gw_core.corporate_card (
    card_id BIGSERIAL PRIMARY KEY,
    card_number VARCHAR(50) UNIQUE NOT NULL, 
    card_name VARCHAR(100) NOT NULL,         
    owner_emp_id VARCHAR(50),                
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP,                
    FOREIGN KEY (owner_emp_id) REFERENCES gw_core.employee(emp_id)
);

DROP TABLE IF EXISTS gw_core.corporate_card_usage;
CREATE TABLE gw_core.corporate_card_usage (
    usage_id BIGSERIAL PRIMARY KEY,
    card_number VARCHAR(50) NOT NULL,        
    emp_id VARCHAR(50) NOT NULL,             
    merchant_name VARCHAR(100) NOT NULL,     
    amount NUMERIC(12,0) NOT NULL,           
    approved_at TIMESTAMP NOT NULL,          
    is_expensed BOOLEAN DEFAULT FALSE,       
    doc_id BIGINT,                           
    FOREIGN KEY (card_number) REFERENCES gw_core.corporate_card(card_number),
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.partner_master (
    partner_id VARCHAR(50) PRIMARY KEY,      
    partner_name VARCHAR(100) NOT NULL,
    business_number VARCHAR(20),             
    partner_type VARCHAR(20) NOT NULL,       
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

CREATE TABLE gw_core.consumable_master (
    item_id VARCHAR(50) PRIMARY KEY,         
    item_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),                    
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

DROP TABLE IF EXISTS gw_core.calendar_event;
CREATE TABLE gw_core.calendar_event (
    event_id BIGSERIAL PRIMARY KEY,
    creator_id VARCHAR(50) NOT NULL,
    event_type VARCHAR(20) NOT NULL,         
    target_dept_id VARCHAR(50),              
    title VARCHAR(255) NOT NULL,
    description TEXT,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (target_dept_id) REFERENCES gw_core.department(dept_id)
);

ALTER TABLE gw_core.employee 
    ADD COLUMN position_name VARCHAR(50),  
    ADD COLUMN duty_name VARCHAR(50),      
    ADD COLUMN phone_number VARCHAR(20),   
    ADD COLUMN office_number VARCHAR(20);  

CREATE TABLE gw_core.leave_usage_log (
    log_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    doc_id BIGINT NOT NULL,              
    leave_type VARCHAR(20) NOT NULL,     
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    deducted_days NUMERIC(5,2) NOT NULL, 
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id),
    FOREIGN KEY (doc_id) REFERENCES gw_core.approval_doc(doc_id)
);

CREATE TABLE gw_core.certificate_issue_log (
    issue_id BIGSERIAL PRIMARY KEY,
    emp_id VARCHAR(50) NOT NULL,
    cert_type VARCHAR(20) NOT NULL,      
    issue_reason VARCHAR(255),           
    issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.bank_account_master (
    account_id BIGSERIAL PRIMARY KEY,
    bank_name VARCHAR(50) NOT NULL,      
CREATE TABLE gw_core.bank_account_master (
    account_id BIGSERIAL PRIMARY KEY,
    bank_name VARCHAR(50) NOT NULL,      
    account_number VARCHAR(100) NOT NULL UNIQUE, 
    account_holder VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_time TIMESTAMP
);

CREATE TABLE gw_core.survey_question (
    question_id BIGSERIAL PRIMARY KEY,
    survey_id BIGINT NOT NULL,
    question_text TEXT NOT NULL,
    question_type VARCHAR(20) NOT NULL,  
    sort_order INT DEFAULT 1,
    FOREIGN KEY (survey_id) REFERENCES gw_core.survey(survey_id)
);

CREATE TABLE gw_core.survey_response (
    response_id BIGSERIAL PRIMARY KEY,
    question_id BIGINT NOT NULL,
    emp_id VARCHAR(50) NOT NULL,
    answer_text TEXT,                    
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES gw_core.survey_question(question_id),
    FOREIGN KEY (emp_id) REFERENCES gw_core.employee(emp_id)
);

CREATE TABLE gw_core.board_comment (
    comment_id BIGSERIAL PRIMARY KEY,
    post_id BIGINT NOT NULL,
    author_id VARCHAR(50) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES gw_core.board_post(post_id),
    FOREIGN KEY (author_id) REFERENCES gw_core.employee(emp_id)
);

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