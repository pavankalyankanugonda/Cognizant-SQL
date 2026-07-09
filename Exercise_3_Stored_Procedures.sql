
CREATE OR REPLACE PROCEDURE ProcessMonthlyInterest AS
    v_rows_updated NUMBER;
BEGIN
    UPDATE Accounts
    SET    Balance      = Balance * 1.01,
           LastModified = SYSDATE
    WHERE  AccountType  = 'Savings';

    v_rows_updated := SQL%ROWCOUNT;
    COMMIT;

    DBMS_OUTPUT.PUT_LINE(
        'SUCCESS: Monthly interest (1%) applied to ' ||
        v_rows_updated || ' savings account(s).');
END ProcessMonthlyInterest;

CREATE OR REPLACE PROCEDURE UpdateEmployeeBonus (
    p_department    IN VARCHAR2,
    p_bonus_percent IN NUMBER
) AS
    v_rows_updated NUMBER;
BEGIN
    UPDATE Employees
    SET    Salary = Salary * (1 + p_bonus_percent / 100)
    WHERE  Department = p_department;

    v_rows_updated := SQL%ROWCOUNT;

    IF v_rows_updated = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'WARNING: No employees found in department: ' || p_department ||
            '. No bonus applied.');
    ELSE
        COMMIT;
        DBMS_OUTPUT.PUT_LINE(
            'SUCCESS: ' || v_rows_updated || ' employee(s) in department "' ||
            p_department || '" received a ' || p_bonus_percent || '% bonus.');
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END UpdateEmployeeBonus;

CREATE OR REPLACE PROCEDURE TransferFunds (
    p_from_account IN NUMBER,
    p_to_account   IN NUMBER,
    p_amount       IN NUMBER
) AS
    v_balance Accounts.Balance%TYPE;
BEGIN
    -- Fetch and lock source account balance
    SELECT Balance
    INTO   v_balance
    FROM   Accounts
    WHERE  AccountID = p_from_account
    FOR UPDATE;

    -- Check for sufficient balance
    IF v_balance < p_amount THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Insufficient balance ($' || v_balance || ') in Account ' ||
            p_from_account || ' to transfer $' || p_amount || '.');
    END IF;

    UPDATE Accounts
    SET    Balance      = Balance - p_amount,
           LastModified = SYSDATE
    WHERE  AccountID    = p_from_account;

    UPDATE Accounts
    SET    Balance      = Balance + p_amount,
           LastModified = SYSDATE
    WHERE  AccountID    = p_to_account;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(
        'SUCCESS: $' || p_amount ||
        ' transferred from Account ' || p_from_account ||
        ' to Account ' || p_to_account || '.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Source Account ' || p_from_account || ' not found.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END TransferFunds;
