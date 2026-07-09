
CREATE OR REPLACE TRIGGER UpdateCustomerLastModified
    BEFORE UPDATE ON Customers
    FOR EACH ROW
BEGIN
    :NEW.LastModified := SYSDATE;
END UpdateCustomerLastModified;

CREATE OR REPLACE TRIGGER LogTransaction
    AFTER INSERT ON Transactions
    FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TransactionID, AccountID, Amount, TransactionType, AuditDate)
    VALUES (:NEW.TransactionID,
            :NEW.AccountID,
            :NEW.Amount,
            :NEW.TransactionType,
            SYSDATE);
END LogTransaction;

CREATE OR REPLACE TRIGGER CheckTransactionRules
    BEFORE INSERT ON Transactions
    FOR EACH ROW
DECLARE
    v_balance Accounts.Balance%TYPE;
BEGIN
    -- Fetch current balance for the account
    SELECT Balance
    INTO   v_balance
    FROM   Accounts
    WHERE  AccountID = :NEW.AccountID;

    IF :NEW.TransactionType = 'Withdrawal' THEN
        IF :NEW.Amount <= 0 THEN
            RAISE_APPLICATION_ERROR(-20002,
                'ERROR: Withdrawal amount must be a positive value.');
        END IF;
        IF v_balance < :NEW.Amount THEN
            RAISE_APPLICATION_ERROR(-20003,
                'ERROR: Withdrawal of $' || :NEW.Amount ||
                ' exceeds the available balance of $' || v_balance ||
                ' in Account ' || :NEW.AccountID || '.');
        END IF;

    ELSIF :NEW.TransactionType = 'Deposit' THEN
        IF :NEW.Amount <= 0 THEN
            RAISE_APPLICATION_ERROR(-20004,
                'ERROR: Deposit amount must be a positive value.');
        END IF;

    ELSE
        RAISE_APPLICATION_ERROR(-20005,
            'ERROR: Invalid TransactionType "' || :NEW.TransactionType ||
            '". Allowed values: Deposit, Withdrawal.');
    END IF;
END CheckTransactionRules;

