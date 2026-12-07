SET SERVEROUTPUT ON;

BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'RBC expiry date: ' ||
        TO_CHAR(
            fn_calculate_expiry_date(
                DATE '2026-01-01',
                'RBC'
            ),
            'DD-MON-YYYY'
        )
    );
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE(
        TO_CHAR(
            fn_calculate_expiry_date(
                DATE '2026-01-01',
                'XYZ'
            ),
            'DD-MON-YYYY'
        )
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error received: ' || SQLERRM);
END;
/