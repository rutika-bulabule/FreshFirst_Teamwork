-- GATE 2: RULE PARAMETER TABLE DESIGN
-- Engine 1: Database and Data Integrity

CREATE TABLE IF NOT EXISTS rule_parameters (
    parameter_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    rule_name VARCHAR(100) NOT NULL,
    parameter_name VARCHAR(100) NOT NULL,
    parameter_value DECIMAL(12,3) NOT NULL,
    unit VARCHAR(30),
    valid_from DATE NOT NULL,
    valid_to DATE DEFAULT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_rule_validity
        CHECK (valid_to IS NULL OR valid_to >= valid_from),
    INDEX idx_rule_active_dates
        (rule_name, is_active, valid_from, valid_to)
);

-- Example data structure only; actual project thresholds
-- must be entered after approval and verification.
