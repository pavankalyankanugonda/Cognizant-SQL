

DECLARE
    CURSOR c_customers IS
        SELECT CustomerID,
               TRUNC(MONTHS_BETWEEN(SYSDATE, DOB) / 12) AS Age
        FROM   Customers;
BEGIN
    FOR rec IN c_customers LOOP
        IF rec.Age > 60 THEN
            UPDATE Loans
            SET    InterestRate = InterestRate - 1
            WHERE  CustomerID   = rec.CustomerID
              AND  InterestRate  > 1;   -- guard: keep rate positive

            DBMS_OUTPUT.PUT_LINE(
                'Discount applied for CustomerID: ' || rec.CustomerID ||
                ' (Age: ' || rec.Age || ')');
        END IF;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Scenario 1 complete: Loan discounts applied.');
END;


DECLARE
    CURSOR c_customers IS
        SELECT CustomerID, Balance FROM Customers;
BEGIN
    FOR rec IN c_customers LOOP
        IF rec.Balance > 10000 THEN
            UPDATE Customers
            SET    IsVIP        = 'TRUE',
                   LastModified = SYSDATE
            WHERE  CustomerID   = rec.CustomerID;

            DBMS_OUTPUT.PUT_LINE(
                'CustomerID ' || rec.CustomerID ||
                ' has been marked as VIP (Balance: $' || rec.Balance || ').');
        ELSE
            UPDATE Customers
            SET    IsVIP        = 'FALSE',
                   LastModified = SYSDATE
            WHERE  CustomerID   = rec.CustomerID;

            DBMS_OUTPUT.PUT_LINE(
                'CustomerID ' || rec.CustomerID ||
                ' is NOT a VIP (Balance: $' || rec.Balance || ').');
        END IF;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Scenario 2 complete: VIP flags updated.');
END;
/



DECLARE
    CURSOR c_loans IS
        SELECT l.LoanID,
               l.CustomerID,
               l.EndDate,
               c.Name AS CustomerName
        FROM   Loans     l
        JOIN   Customers c ON c.CustomerID = l.CustomerID
        WHERE  l.EndDate BETWEEN SYSDATE AND SYSDATE + 30;

    v_count NUMBER := 0;
BEGIN
    FOR rec IN c_loans LOOP
        v_count := v_count + 1;
        DBMS_OUTPUT.PUT_LINE(
            'REMINDER >> Customer: ' || rec.CustomerName ||
            ' (ID: '    || rec.CustomerID || ')' ||
            ' | Loan ID: ' || rec.LoanID ||
            ' | Due Date: ' || TO_CHAR(rec.EndDate, 'DD-MON-YYYY'));
    END LOOP;

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No loans are due within the next 30 days.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Scenario 3 complete: ' || v_count || ' reminder(s) printed.');
END;
/
