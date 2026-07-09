
DECLARE
    CURSOR GenerateMonthlyStatements IS
        SELECT c.CustomerID,
               c.Name            AS CustomerName,
               t.TransactionID,
               t.TransactionDate,
               t.Amount,
               t.TransactionType
        FROM   Customers    c
        JOIN   Accounts     a ON a.CustomerID  = c.CustomerID
        JOIN   Transactions t ON t.AccountID   = a.AccountID
        WHERE  TRUNC(t.TransactionDate, 'MM') = TRUNC(SYSDATE, 'MM')
        ORDER BY c.CustomerID, t.TransactionDate;

    v_prev_customer NUMBER := -1;
    v_txn_count     NUMBER := 0;
BEGIN
    FOR rec IN GenerateMonthlyStatements LOOP
        IF rec.CustomerID <> v_prev_customer THEN
            IF v_prev_customer <> -1 THEN
                DBMS_OUTPUT.PUT_LINE(RPAD('=', 60, '='));
            END IF;
            DBMS_OUTPUT.PUT_LINE(RPAD('=', 60, '='));
            DBMS_OUTPUT.PUT_LINE(
                'Monthly Statement for: ' || rec.CustomerName ||
                '  (CustomerID: ' || rec.CustomerID || ')');
            DBMS_OUTPUT.PUT_LINE(
                'Month: ' || TO_CHAR(SYSDATE, 'MONTH YYYY'));
            DBMS_OUTPUT.PUT_LINE(RPAD('-', 60, '-'));
            v_prev_customer := rec.CustomerID;
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            '  Txn #'  || rec.TransactionID ||
            '  | '     || TO_CHAR(rec.TransactionDate, 'DD-MON-YYYY') ||
            '  | '     || RPAD(rec.TransactionType, 12) ||
            '  | $'    || rec.Amount);

        v_txn_count := v_txn_count + 1;
    END LOOP;

    IF v_txn_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'No transactions found for ' || TO_CHAR(SYSDATE, 'MONTH YYYY') || '.');
    ELSE
        DBMS_OUTPUT.PUT_LINE(RPAD('=', 60, '='));
        DBMS_OUTPUT.PUT_LINE(
            'Total transactions printed: ' || v_txn_count);
    END IF;
END;

DECLARE
    v_annual_fee CONSTANT NUMBER := 500;   

    CURSOR ApplyAnnualFee IS
        SELECT AccountID, Balance
        FROM   Accounts
        FOR UPDATE;                         
BEGIN
    FOR rec IN ApplyAnnualFee LOOP
        IF rec.Balance >= v_annual_fee THEN
            UPDATE Accounts
            SET    Balance      = Balance - v_annual_fee,
                   LastModified = SYSDATE
            WHERE  CURRENT OF ApplyAnnualFee;

            DBMS_OUTPUT.PUT_LINE(
                'AccountID: ' || rec.AccountID ||
                ' | Annual fee $' || v_annual_fee || ' deducted.' ||
                ' | New Balance: $' || (rec.Balance - v_annual_fee));
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'AccountID: ' || rec.AccountID ||
                ' | Balance $' || rec.Balance ||
                ' too low to deduct annual fee. Skipped.');
        END IF;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Annual fee processing complete.');
END;

DECLARE
    CURSOR UpdateLoanInterestRates IS
        SELECT LoanID, LoanAmount, InterestRate
        FROM   Loans
        FOR UPDATE;

    v_new_rate NUMBER;
BEGIN
    FOR rec IN UpdateLoanInterestRates LOOP
        -- Apply new policy based on loan amount
        IF rec.LoanAmount > 5000 THEN
            v_new_rate := 8;
        ELSE
            v_new_rate := 6;
        END IF;

        UPDATE Loans
        SET    InterestRate = v_new_rate
        WHERE  CURRENT OF UpdateLoanInterestRates;

        DBMS_OUTPUT.PUT_LINE(
            'LoanID: '     || rec.LoanID ||
            ' | Amount: $' || rec.LoanAmount ||
            ' | Old Rate: '|| rec.InterestRate || '%' ||
            ' | New Rate: '|| v_new_rate       || '%');
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Loan interest rates updated successfully per new policy.');
END;

