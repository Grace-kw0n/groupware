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