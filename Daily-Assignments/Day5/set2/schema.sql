DROP DATABASE IF EXISTS bank_db;
CREATE DATABASE bank_db;
USE bank_db;

CREATE TABLE branch (
    branch_id   INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(60) NOT NULL UNIQUE,
    city        VARCHAR(40) NOT NULL
);

CREATE TABLE relationship_manager (
    rm_id     INT AUTO_INCREMENT PRIMARY KEY,
    rm_name   VARCHAR(60) NOT NULL,
    branch_id INT NOT NULL,
    CONSTRAINT fk_rm_branch FOREIGN KEY (branch_id)
        REFERENCES branch(branch_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE customer (
    customer_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(80)  NOT NULL,
    address       VARCHAR(150) NOT NULL,
    phone         VARCHAR(15)  NOT NULL
);

CREATE TABLE account (
    account_id     INT AUTO_INCREMENT PRIMARY KEY,
    account_number VARCHAR(12) NOT NULL UNIQUE,
    customer_id    INT NOT NULL,
    rm_id          INT NOT NULL,
    account_type   VARCHAR(10) NOT NULL,
    balance        DECIMAL(12,2) NOT NULL DEFAULT 0,
    opened_date    DATE NOT NULL,
    status         VARCHAR(10) NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_type    CHECK (account_type IN ('Savings','Current')),
    CONSTRAINT chk_status  CHECK (status IN ('Active','Closed')),
    CONSTRAINT chk_balance CHECK (account_type = 'Current' OR balance >= 0),
    CONSTRAINT fk_acc_cust FOREIGN KEY (customer_id)
        REFERENCES customer(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_acc_rm FOREIGN KEY (rm_id)
        REFERENCES relationship_manager(rm_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE txn (
    txn_id      INT AUTO_INCREMENT PRIMARY KEY,
    account_id  INT NOT NULL,
    txn_type    VARCHAR(12) NOT NULL,
    amount      DECIMAL(12,2) NOT NULL,
    txn_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description VARCHAR(100),
    CONSTRAINT chk_txn_type CHECK (txn_type IN ('Deposit','Withdrawal','Transfer')),
    CONSTRAINT chk_amount   CHECK (amount > 0),
    CONSTRAINT fk_txn_acc FOREIGN KEY (account_id)
        REFERENCES account(account_id) ON DELETE CASCADE ON UPDATE CASCADE
);
