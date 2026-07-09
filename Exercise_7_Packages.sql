


CREATE OR REPLACE PACKAGE CustomerManagement AS

    PROCEDURE AddCustomer (
        p_id      IN NUMBER,
        p_name    IN VARCHAR2,
        p_dob     IN DATE,
        p_balance IN NUMBER
    );

    PROCEDURE UpdateCustomer (
        p_id      IN NUMBER,
        p_name    IN VARCHAR2 DEFAULT NULL,
        p_balance IN NUMBER   DEFAULT NULL
    );

    FUNCTION GetCustomerBalance (p_id IN NUMBER) RETURN NUMBER;

END CustomerManagement;
/

-- Package Body
CREATE OR REPLACE PACKAGE BODY CustomerManagement AS

    PROCEDURE AddCustomer (
        p_id      IN NUMBER,
        p_name    IN VARCHAR2,
        p_dob     IN DATE,
        p_balance IN NUMBER
    ) AS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM   Customers
        WHERE  CustomerID = p_id;

        IF v_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: CustomerID ' || p_id || ' already exists.');
            RETURN;
        END IF;

        INSERT INTO Customers VALUES (p_id, p_name, p_dob, p_balance, SYSDATE);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE(
            'SUCCESS: Customer "' || p_name || '" (ID: ' || p_id || ') added.');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('ERROR (AddCustomer): ' || SQLERRM);
    END AddCustomer;

    -- Update name and/or balance; NVL keeps existing value if NULL passed
    PROCEDURE UpdateCustomer (
        p_id      IN NUMBER,
        p_name    IN VARCHAR2 DEFAULT NULL,
        p_balance IN NUMBER   DEFAULT NULL
    ) AS
    BEGIN
        UPDATE Customers
        SET    Name         = NVL(p_name,    Name),
               Balance      = NVL(p_balance, Balance),
               LastModified = SYSDATE
        WHERE  CustomerID   = p_id;

        IF SQL%ROWCOUNT = 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: CustomerID ' || p_id || ' not found.');
        ELSE
            COMMIT;
            DBMS_OUTPUT.PUT_LINE(
                'SUCCESS: CustomerID ' || p_id || ' updated.');
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('ERROR (UpdateCustomer): ' || SQLERRM);
    END UpdateCustomer;

    FUNCTION GetCustomerBalance (p_id IN NUMBER) RETURN NUMBER AS
        v_balance Customers.Balance%TYPE;
    BEGIN
        SELECT Balance INTO v_balance
        FROM   Customers
        WHERE  CustomerID = p_id;
        RETURN v_balance;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: CustomerID ' || p_id || ' not found.');
            RETURN NULL;
    END GetCustomerBalance;

END CustomerManagement;

CREATE OR REPLACE PACKAGE EmployeeManagement AS

    PROCEDURE HireEmployee (
        p_id         IN NUMBER,
        p_name       IN VARCHAR2,
        p_position   IN VARCHAR2,
        p_salary     IN NUMBER,
        p_department IN VARCHAR2,
        p_hire_date  IN DATE DEFAULT SYSDATE
    );

    PROCEDURE UpdateEmployee (
        p_id         IN NUMBER,
        p_position   IN VARCHAR2 DEFAULT NULL,
        p_salary     IN NUMBER   DEFAULT NULL,
        p_department IN VARCHAR2 DEFAULT NULL
    );

    FUNCTION CalculateAnnualSalary (p_id IN NUMBER) RETURN NUMBER;

END EmployeeManagement;

CREATE OR REPLACE PACKAGE BODY EmployeeManagement AS

    PROCEDURE HireEmployee (
        p_id         IN NUMBER,
        p_name       IN VARCHAR2,
        p_position   IN VARCHAR2,
        p_salary     IN NUMBER,
        p_department IN VARCHAR2,
        p_hire_date  IN DATE DEFAULT SYSDATE
    ) AS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM   Employees
        WHERE  EmployeeID = p_id;

        IF v_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: EmployeeID ' || p_id || ' already exists.');
            RETURN;
        END IF;

        INSERT INTO Employees
        VALUES (p_id, p_name, p_position, p_salary, p_department, p_hire_date);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE(
            'SUCCESS: Employee "' || p_name || '" (ID: ' || p_id || ') hired.');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('ERROR (HireEmployee): ' || SQLERRM);
    END HireEmployee;

    -- Update position, salary, and/or department; NULL keeps existing value
    PROCEDURE UpdateEmployee (
        p_id         IN NUMBER,
        p_position   IN VARCHAR2 DEFAULT NULL,
        p_salary     IN NUMBER   DEFAULT NULL,
        p_department IN VARCHAR2 DEFAULT NULL
    ) AS
    BEGIN
        UPDATE Employees
        SET    Position   = NVL(p_position,   Position),
               Salary     = NVL(p_salary,     Salary),
               Department = NVL(p_department, Department)
        WHERE  EmployeeID = p_id;

        IF SQL%ROWCOUNT = 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: EmployeeID ' || p_id || ' not found.');
        ELSE
            COMMIT;
            DBMS_OUTPUT.PUT_LINE(
                'SUCCESS: EmployeeID ' || p_id || ' updated.');
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('ERROR (UpdateEmployee): ' || SQLERRM);
    END UpdateEmployee;

    FUNCTION CalculateAnnualSalary (p_id IN NUMBER) RETURN NUMBER AS
        v_salary Employees.Salary%TYPE;
    BEGIN
        SELECT Salary INTO v_salary
        FROM   Employees
        WHERE  EmployeeID = p_id;
        RETURN v_salary * 12;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: EmployeeID ' || p_id || ' not found.');
            RETURN NULL;
    END CalculateAnnualSalary;

END EmployeeManagement;

CREATE OR REPLACE PACKAGE AccountOperations AS

    PROCEDURE OpenAccount (
        p_account_id   IN NUMBER,
        p_customer_id  IN NUMBER,
        p_account_type IN VARCHAR2,
        p_balance      IN NUMBER DEFAULT 0
    );

    PROCEDURE CloseAccount (p_account_id IN NUMBER);

    FUNCTION GetTotalBalance (p_customer_id IN NUMBER) RETURN NUMBER;

END AccountOperations;
/

CREATE OR REPLACE PACKAGE BODY AccountOperations AS

    PROCEDURE OpenAccount (
        p_account_id   IN NUMBER,
        p_customer_id  IN NUMBER,
        p_account_type IN VARCHAR2,
        p_balance      IN NUMBER DEFAULT 0
    ) AS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM   Accounts
        WHERE  AccountID = p_account_id;

        IF v_count > 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: AccountID ' || p_account_id || ' already exists.');
            RETURN;
        END IF;

        SELECT COUNT(*) INTO v_count
        FROM   Customers
        WHERE  CustomerID = p_customer_id;

        IF v_count = 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: CustomerID ' || p_customer_id ||
                ' does not exist. Cannot open account.');
            RETURN;
        END IF;

        INSERT INTO Accounts
        VALUES (p_account_id, p_customer_id, p_account_type, p_balance, SYSDATE);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE(
            'SUCCESS: ' || p_account_type ||
            ' account (ID: ' || p_account_id ||
            ') opened for CustomerID ' || p_customer_id ||
            ' with initial balance $' || p_balance || '.');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('ERROR (OpenAccount): ' || SQLERRM);
    END OpenAccount;

    PROCEDURE CloseAccount (p_account_id IN NUMBER) AS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM   Accounts
        WHERE  AccountID = p_account_id;

        IF v_count = 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'ERROR: AccountID ' || p_account_id || ' not found.');
            RETURN;
        END IF;

        DELETE FROM Transactions WHERE AccountID = p_account_id;
        DELETE FROM Accounts     WHERE AccountID = p_account_id;
        COMMIT;
        DBMS_OUTPUT.PUT_LINE(
            'SUCCESS: Account ' || p_account_id || ' closed and records removed.');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('ERROR (CloseAccount): ' || SQLERRM);
    END CloseAccount;

    -- Return sum of balances across all accounts for a customer
    FUNCTION GetTotalBalance (p_customer_id IN NUMBER) RETURN NUMBER AS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(Balance), 0)
        INTO   v_total
        FROM   Accounts
        WHERE  CustomerID = p_customer_id;
        RETURN v_total;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('ERROR (GetTotalBalance): ' || SQLERRM);
            RETURN NULL;
    END GetTotalBalance;

END AccountOperations;
