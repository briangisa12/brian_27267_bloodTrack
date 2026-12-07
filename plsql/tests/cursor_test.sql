SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE('Testing explicit cursor and BULK COLLECT');

    pr_list_available_units_bulk;

END;
/