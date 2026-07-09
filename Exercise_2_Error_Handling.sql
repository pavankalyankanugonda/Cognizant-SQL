
CREATE OR REPLACE PROCEDURE SafeTransferFunds (
    p_from_account IN NUMBER,
    p_to_account   IN NUMBER,
    p_amount       IN NUMBER
) AS
    v_from_balance     Accounts.Balance%TYPE;
    insufficient_funds EXCEPTION;
BEGIN
    -- Lock source row to prevent concurrent modification
    SELECT Balance
    INTO   v_from_balance
    FROM   Accounts
    WHERE  AccountID = p_from_account
    FOR UPDATE;

    IF v_from_balance < p_amount THEN
        RAISE insufficient_funds;
    END IF;

    -- Debit source account
    UPDATE Accounts
    SET    Balance      = Balance - p_amount,
           LastModified = SYSDATE
    WHERE  AccountID    = p_from_account;

    -- Credit destination account
    UPDATE Accounts
    SET    Balance      = Balance + p_amount,
           LastModified = SYSDATE
    WHERE  AccountID    = p_to_account;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(
        'SUCCESS: Transferred $' || p_amount ||
        ' from Account ' || p_from_account ||
        ' to Account '   || p_to_account || '.');

EXCEPTION
    WHEN insufficient_funds THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Insufficient funds in Account ' || p_from_account ||
            '. Transfer of $' || p_amount || ' aborted.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Account ' || p_from_account || ' not found. Transfer aborted.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Unexpected error during transfer. ' || SQLERRM);
END SafeTransferFunds;

CREATE OR REPLACE PROCEDURE UpdateSalary (
    p_employee_id IN NUMBER,
    p_percentage  IN NUMBER
) AS
    v_count NUMBER;
BEGIN
    -- Check if employee exists
    SELECT COUNT(*)
    INTO   v_count
    FROM   Employees
    WHERE  EmployeeID = p_employee_id;

    IF v_count = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;

    UPDATE Employees
    SET    Salary = Salary * (1 + p_percentage / 100)
    WHERE  EmployeeID = p_employee_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(
        'SUCCESS: Salary for EmployeeID ' || p_employee_id ||
        ' increased by ' || p_percentage || '%.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: EmployeeID ' || p_employee_id ||
            ' does not exist. Salary update skipped.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Unexpected error during salary update. ' || SQLERRM);
END UpdateSalary;

CREATE OR REPLACE PROCEDURE AddNewCustomer (
    p_customer_id IN NUMBER,
    p_name        IN VARCHAR2,
    p_dob         IN DATE,
    p_balance     IN NUMBER
) AS
    v_count            NUMBER;
    duplicate_customer EXCEPTION;
    PRAGMA EXCEPTION_INIT(duplicate_customer, -1); 
BEGIN
    SELECT COUNT(*)
    INTO   v_count
    FROM   Customers
    WHERE  CustomerID = p_customer_id;

    IF v_count > 0 THEN
        RAISE duplicate_customer;
    END IF;

    INSERT INTO Customers (CustomerID, Name, DOB, Balance, LastModified)
    VALUES (p_customer_id, p_name, p_dob, p_balance, SYSDATE);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(
        'SUCCESS: Customer ' || p_name ||
        ' (ID: ' || p_customer_id || ') added successfully.');

EXCEPTION
    WHEN duplicate_customer THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Customer with ID ' || p_customer_id ||
            ' already exists. Insertion prevented.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Unexpected error while adding customer. ' || SQLERRM);
END AddNewCustomer;
/

-- 