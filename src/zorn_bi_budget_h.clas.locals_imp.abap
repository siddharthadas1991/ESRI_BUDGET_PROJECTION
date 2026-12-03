CLASS lhc_header DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR header RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR header RESULT result.

    METHODS validateentry FOR VALIDATE ON SAVE
       keys FOR header~validateentry.
    METHODS copybudget FOR MODIFY
       keys FOR ACTION header~copybudget.

    METHODS setdefault FOR MODIFY
       keys FOR ACTION header~setdefault RESULT result.

    METHODS precheck_setdefault FOR PRECHECK
       keys FOR ACTION header~setdefault.


    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION header~uploadexcel.
    METHODS togglerelease FOR MODIFY
       keys FOR ACTION header~togglerelease RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      keys REQUEST requested_features FOR header RESULT result.

    " Helpers for the Excel upload
    METHODS is_same
      IMPORTING iv_stored      TYPE csequence
                iv_excel       TYPE csequence
      RETURNING VALUE(rv_same) TYPE abap_boolean.

    METHODS to_code
      IMPORTING iv_value       TYPE csequence
      RETURNING VALUE(rv_code) TYPE string.


ENDCLASS.

CLASS lhc_header IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD validateentry.

    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
    ENTITY header
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result)
    REPORTED DATA(lt_reported)
    FAILED DATA(lt_failed).

    LOOP AT lt_result INTO DATA(ls_result).

      IF ls_result-budgproj IS INITIAL.
        APPEND VALUE #( %tky = ls_result-%tky )
        TO failed-header.
        "IS INITAL IS TO CHECK THE NULL OR BLANK VALUE
        reported-header = VALUE #( BASE reported-header
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_IntOr1'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Type selection is mandatory !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                         %element-budgproj = if_abap_behv=>mk-on
                                     )
        ).
      ENDIF.

      IF ls_result-budgetver IS INITIAL.
        APPEND VALUE #( %tky = ls_result-%tky )
        TO failed-header.
        "IS INITAL IS TO CHECK THE NULL OR BLANK VALUE
        reported-header = VALUE #( BASE reported-header
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_IntOr1'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Version selection is mandatory !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                         %element-budgetver = if_abap_behv=>mk-on
                                     )
        ).
      ENDIF.

      IF ls_result-fiscalyr IS INITIAL.
        APPEND VALUE #( %tky = ls_result-%tky )
        TO failed-header.
        "IS INITAL IS TO CHECK THE NULL OR BLANK VALUE
        reported-header = VALUE #( BASE reported-header
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_IntOr1'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Fiscal year selection is mandatory !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                         %element-fiscalyr = if_abap_behv=>mk-on
                                     )
        ).
      ENDIF.

*      IF ls_result-set_release = abap_true.
*        APPEND VALUE #( %tky = ls_result-%tky )
*        TO failed-header.
*        "IS INITAL IS TO CHECK THE NULL OR BLANK VALUE
*        reported-header = VALUE #( BASE reported-header
*                                     (
*                                         %tky = ls_result-%tky
*                                         %state_area = 'Validate_IntOr1'
*                                         %msg = new_message(
*                                                  id       = 'SY'
*                                                  number   = '002'
*                                                  v1       = 'Save not allowed , document is released !!'
*                                                  severity = if_abap_behv_message=>severity-error
*                                                )
*                                         %element-fiscalyr = if_abap_behv=>mk-on
*                                     )
*        ).
*
*
*      ENDIF.



      SELECT COUNT( * ) FROM zorn_rv_budget_h WITH PRIVILEGED ACCESS
      WHERE budgproj = @ls_result-budgproj
      AND budgetver = @ls_result-budgetver
      AND fiscalyr = @ls_result-fiscalyr
      AND sapuuid <> @ls_result-%key-sapuuid
      INTO @DATA(ls_data_count).

      IF ls_data_count > 0.

        APPEND VALUE #( %tky = ls_result-%tky )
        TO failed-header.
        reported-header = VALUE #( BASE reported-header
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_DuplicateC'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Duplicate fiscal & version entry found !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                     )
        ).

      ENDIF.


      READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header BY \_details
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result_details)
      REPORTED DATA(lt_reported_details)
      FAILED DATA(lt_failed_details).

      IF lt_result_details IS INITIAL.
        APPEND VALUE #( %tky = ls_result-%tky )
           TO failed-header.
        "IS INITAL IS TO CHECK THE NULL OR BLANK VALUE
        reported-header = VALUE #( BASE reported-header
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_etails'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Details can not be empty !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                         %element-budgetver = if_abap_behv=>mk-on
                                     )
        ).

      ENDIF.

      APPEND VALUE #( %tky        = ls_result-%tky
                      %state_area = 'Validate_Duplicate' ) TO reported-header.

      LOOP AT lt_result_details INTO DATA(ls_result_details)
           WHERE h_sap_uuid = ls_result-sapuuid.

        DATA(lv_count) = 0.

*     Count the lines having the same values
        LOOP AT lt_result_details TRANSPORTING NO FIELDS
             WHERE h_sap_uuid    = ls_result_details-h_sap_uuid
               AND acctgroup = ls_result_details-acctgroup
               AND parentdiv = ls_result_details-parentdiv
               AND vertical = ls_result_details-vertical.
          lv_count = lv_count + 1.
        ENDLOOP.

*     1 = only this line, more than 1 = repeated
        IF lv_count > 1.

          APPEND VALUE #( %tky = ls_result-%tky ) TO failed-header.

          APPEND VALUE #( %tky        = ls_result-%tky
                          %state_area = 'Validate_Duplicate'
                          %msg        = new_message(
                                          id       = 'SY'
                                          number   = '002'
                                          v1       = 'Duplicate lines found !!'
                                          severity = if_abap_behv_message=>severity-error ) )
                 TO reported-header.

          EXIT.   " one error message is enough
        ENDIF.

      ENDLOOP.
    ENDLOOP.



  ENDMETHOD.

  METHOD copybudget.

    DATA lt_header_create  TYPE TABLE FOR CREATE zorn_rv_budget_h\\header.
    DATA lt_details_create TYPE TABLE FOR CREATE zorn_rv_budget_h\\header\_details.
    DATA ls_details_create TYPE STRUCTURE FOR CREATE zorn_rv_budget_h\\header\_details.
    DATA lv_count          TYPE i.

    DATA lv_markup TYPE p LENGTH 16 DECIMALS 2.




    "--- 1. All three popup fields must be filled
    LOOP AT keys INTO DATA(ls_key)
         WHERE %param-fiscalyr  IS INITIAL
            OR %param-budgetver IS INITIAL
            OR %param-budgproj  IS INITIAL.
      APPEND VALUE #( %tky = ls_key-%tky ) TO failed-header.
      APPEND VALUE #( %tky = ls_key-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = 'Please enter Fiscal Year, Budget Version and Type' ) )
             TO reported-header.


    ENDLOOP.
    CHECK failed-header IS INITIAL.

    "--- 2. Read the document to copy: header + all its lines
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_headers)
      ENTITY header BY \_details
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_lines).



    "--- 3. Build the new header (popup values + copied totals) and copies of its lines
    LOOP AT lt_headers INTO DATA(ls_header).

      DATA(ls_copy) = keys[ %is_draft = ls_header-%is_draft
                            sapuuid   = ls_header-sapuuid ].

      lv_markup = ls_copy-%param-markperc.

      APPEND VALUE #( %cid        = ls_copy-%cid
                      %is_draft   = ls_copy-%param-%is_draft
                      fiscalyr    = ls_copy-%param-fiscalyr
                      budgetver   = ls_copy-%param-budgetver
                      budgproj    = ls_copy-%param-budgproj
                      markup_perc = ls_copy-%param-markperc
                      base_budget_ver = ls_header-budgetver
                      base_budget_sapid = ls_header-%key-sapuuid
                      base_budget_fyr = ls_header-fiscalyr
                      q1tot       = ls_header-q1tot
                      q2tot       = ls_header-q2tot
                      q3tot       = ls_header-q3tot
                      q4tot       = ls_header-q4tot
                      fiscalyrtot = ls_header-fiscalyrtot )
             TO lt_header_create.

      CLEAR ls_details_create.
      ls_details_create-%cid_ref  = ls_copy-%cid.        " link lines to the new header
      ls_details_create-%is_draft = ls_copy-%param-%is_draft.

      LOOP AT lt_lines INTO DATA(ls_line)
           WHERE h_sap_uuid = ls_header-sapuuid
             AND %is_draft  = ls_header-%is_draft.
        lv_count += 1.
        APPEND VALUE #( %cid      = |LINE{ lv_count }|
                        %is_draft = ls_copy-%param-%is_draft
                        acctgroup = ls_line-acctgroup
                        parentdiv = ls_line-parentdiv
                        vertical  = ls_line-vertical
                        line_no   = ls_line-line_no
                        q1        = ls_line-q1 + ( ( ls_line-q1 * lv_markup ) / 100 )
                        q2        = ls_line-q2 + ( ( ls_line-q2 * lv_markup ) / 100 )
                        q3        = ls_line-q3 + ( ( ls_line-q3 * lv_markup ) / 100 )
                        q4        = ls_line-q4 + ( ( ls_line-q4 * lv_markup ) / 100 )
                        fyrtot    = ls_line-fyrtot )
               TO ls_details_create-%target.
      ENDLOOP.

      APPEND ls_details_create TO lt_details_create.

    ENDLOOP.

    "--- 4. Create the new document (header + lines) in one go
    MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        CREATE FIELDS ( fiscalyr budgetver budgproj q1tot q2tot q3tot q4tot fiscalyrtot markup_perc base_budget_ver base_budget_sapid base_budget_fyr )
          WITH lt_header_create
        CREATE BY \_details
          FIELDS ( acctgroup parentdiv vertical line_no q1 q2 q3 q4 fyrtot )
          WITH lt_details_create
      MAPPED mapped
      FAILED failed
      REPORTED reported.



  ENDMETHOD.

  METHOD precheck_setdefault.

    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        FIELDS ( budgproj fiscalyr budgetver setdeflt )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_headers).

    LOOP AT lt_headers INTO DATA(ls_header).

      " Only saved documents can be made default
      IF ls_header-%is_draft = if_abap_behv=>mk-on.
        APPEND VALUE #( %tky = ls_header-%tky ) TO failed-header.
        APPEND VALUE #( %tky = ls_header-%tky
                        %msg = new_message( id       = 'SY'
                                            number   = '002'
                                            v1       = 'Save the document first'
                                            severity = if_abap_behv_message=>severity-error ) )
               TO reported-header.
        CONTINUE.
      ENDIF.

      " Already default -> nothing to ask
      IF ls_header-setdeflt = abap_true.
        CONTINUE.
      ENDIF.

      " Is another version of the same Type + Fiscal Year already default?
      SELECT SINGLE FROM zorn_dt_budget_h
        FIELDS budget_ver
        WHERE budg_proj = @ls_header-budgproj
          AND fiscal_yr = @ls_header-fiscalyr
          AND set_deflt = @abap_true
          AND sap_uuid <> @ls_header-sapuuid
        INTO @DATA(lv_old_version).

      IF sy-subrc = 0.
        " WARNING (no failed entry) -> Fiori shows the Yes/Cancel popup
        APPEND VALUE #( %tky = ls_header-%tky
                        %msg = new_message(
                                 id       = 'SY'
                                 number   = '002'
                                 v1       = |Version-{ lv_old_version } is already default. Change default to Version-{ ls_header-budgetver }?|
                                 severity = if_abap_behv_message=>severity-warning ) )
               TO reported-header.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD setdefault.

    DATA lt_update TYPE TABLE FOR UPDATE zorn_rv_budget_h\\header.

    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        FIELDS ( budgproj fiscalyr budgetver setdeflt )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_headers).

    LOOP AT lt_headers INTO DATA(ls_header).

      " 1. Find the version(s) currently default for the same Type + Fiscal Year
      SELECT FROM zorn_dt_budget_h
        FIELDS sap_uuid
        WHERE budg_proj = @ls_header-budgproj
          AND fiscal_yr = @ls_header-fiscalyr
          AND set_deflt = @abap_true
          AND sap_uuid <> @ls_header-sapuuid
        INTO TABLE @DATA(lt_old_defaults).

      " 2. Un-default them (e.g. V1 -> No)
      LOOP AT lt_old_defaults INTO DATA(ls_old).
        APPEND VALUE #( %is_draft = if_abap_behv=>mk-off
                        sapuuid   = ls_old-sap_uuid
                        setdeflt  = abap_false ) TO lt_update.
      ENDLOOP.

      " 3. Make this one the default (e.g. V2 -> Yes)
      APPEND VALUE #( %tky     = ls_header-%tky
                      setdeflt = abap_true ) TO lt_update.

    ENDLOOP.

    MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        UPDATE FIELDS ( setdeflt )
        WITH lt_update
      FAILED failed
      REPORTED reported.

    " 4. Send the updated document back so the screen refreshes
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #( FOR ls_res IN lt_result
                      ( %tky   = ls_res-%tky
                        %param = ls_res ) ).

  ENDMETHOD.

  METHOD uploadexcel.

    TYPES: BEGIN OF ty_excel,
             acctgroup TYPE string,   " A
             parentdiv TYPE string,   " B
             vertical  TYPE string,   " C
             q1        TYPE string,   " D
             q2        TYPE string,   " E
             q3        TYPE string,   " F
             q4        TYPE string,   " G
           END OF ty_excel.


    CONSTANTS gc_swp TYPE string VALUE 'SWP'.

    DATA lt_excel   TYPE STANDARD TABLE OF ty_excel WITH EMPTY KEY.
    DATA lt_update  TYPE TABLE FOR UPDATE zorn_rv_budget_h\\details.
    DATA lt_create  TYPE TABLE FOR CREATE zorn_rv_budget_h\\header\_details.
    DATA ls_create  TYPE STRUCTURE FOR CREATE zorn_rv_budget_h\\header\_details.
    DATA ls_new     LIKE LINE OF ls_create-%target.
    DATA lv_q1      TYPE zorn_dt_budget_d-q1.
    DATA lv_q2      TYPE zorn_dt_budget_d-q2.
    DATA lv_q3      TYPE zorn_dt_budget_d-q3.
    DATA lv_q4      TYPE zorn_dt_budget_d-q4.
    DATA lv_found   TYPE abap_boolean.
    DATA lv_cid     TYPE i.
    DATA lv_updated TYPE i.
    DATA lv_added   TYPE i.

    " validation helpers
    DATA lt_acct   TYPE SORTED TABLE OF string WITH NON-UNIQUE KEY table_line.
    DATA lt_pdiv   TYPE SORTED TABLE OF string WITH NON-UNIQUE KEY table_line.
    DATA lt_vert   TYPE SORTED TABLE OF string WITH NON-UNIQUE KEY table_line.
    DATA lt_errors TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    DATA lv_acct   TYPE string.
    DATA lv_pdiv   TYPE string.
    DATA lv_vert   TYPE string.
    DATA lv_vrow   TYPE i.

    "--- 0. Load the valid values once (replace with your master tables / value-help views)
    SELECT FROM zorn_vh_acgrp1   FIELDS accountgroup WHERE 1 = 1 INTO TABLE @DATA(lt_m_acct) .
    SELECT FROM zorn_vh_acgrp2 FIELDS parentdivision WHERE 1 = 1 INTO TABLE @DATA(lt_m_pdiv).
    SELECT FROM zorn_vh_std_verc  FIELDS code WHERE 1 = 1 INTO TABLE @DATA(lt_m_vert).

    lt_acct = VALUE #( FOR a IN lt_m_acct ( to_upper( condense( |{ a-accountgroup }| ) ) ) ).
    lt_pdiv = VALUE #( FOR p IN lt_m_pdiv ( to_upper( condense( |{ p-parentdivision }| ) ) ) ).
    lt_vert = VALUE #( FOR v IN lt_m_vert ( to_upper( condense( |{ v-code }| ) ) ) ).

    LOOP AT keys INTO DATA(ls_key).

      CLEAR: lv_updated, lv_added.

      "--- 1. A file must be selected
      IF ls_key-%param-_file-attachment IS INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-header.
        APPEND VALUE #( %tky = ls_key-%tky
                        %msg = new_message( id       = 'SY'
                                            number   = '002'
                                            v1       = 'Please select an Excel file'
                                            severity = if_abap_behv_message=>severity-error ) )
               TO reported-header.
        CONTINUE.
      ENDIF.

      "--- 2. Read the Excel: sheet 1, columns A-G, from row 2
      CLEAR lt_excel.
      TRY.
          DATA(lo_sheet) = xco_cp_xlsx=>document->for_file_content( ls_key-%param-_file-attachment
                             )->read_access( )->get_workbook( )->worksheet->at_position( 1 ).

          DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                               )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                               )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'G' )
                               )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                               )->get_pattern( ).

          lo_sheet->select( lo_pattern
            )->row_stream(
            )->operation->write_to( REF #( lt_excel )
            )->set_value_transformation( xco_cp_xlsx_read_access=>value_transformation->string_value
            )->if_xco_xlsx_ra_operation~execute( ).

        CATCH cx_root.
          APPEND VALUE #( %tky = ls_key-%tky ) TO failed-header.
          APPEND VALUE #( %tky = ls_key-%tky
                          %msg = new_message( id       = 'SY'
                                              number   = '002'
                                              v1       = 'File is not a valid Excel (.xlsx)'
                                              severity = if_abap_behv_message=>severity-error ) )
                 TO reported-header.
          CONTINUE.
      ENDTRY.

      "--- 2b. Validate Account Group / Parent Division / Vertical (whole file or nothing)
      CLEAR lt_errors.

      LOOP AT lt_excel INTO DATA(ls_chk).
        lv_vrow = sy-tabix + 1.                         " Excel row number
        IF ls_chk IS INITIAL.
          CONTINUE.
        ENDIF.

        " accept both "CODE" and "CODE - Description"
        lv_acct = to_upper( to_code( ls_chk-acctgroup ) ).
        lv_pdiv = to_upper( to_code( ls_chk-parentdiv ) ).
        lv_vert = to_upper( to_code( ls_chk-vertical ) ).

        " Account Group: mandatory + must exist
        IF NOT line_exists( lt_acct[ table_line = lv_acct ] ).
          APPEND |Row { lv_vrow }: Account Group '{ lv_acct }' is invalid| TO lt_errors.
        ENDIF.

        " Parent Division: must exist
        IF NOT line_exists( lt_pdiv[ table_line = lv_pdiv ] ).
          APPEND |Row { lv_vrow }: Parent Division '{ lv_pdiv }' is invalid| TO lt_errors.
        ELSEIF lv_pdiv = gc_swp
           AND lv_vert IS NOT INITIAL
           AND NOT line_exists( lt_vert[ table_line = lv_vert ] ).
          " Vertical is checked ONLY for SWP; for other divisions it is not validated
          APPEND |Row { lv_vrow }: Vertical '{ lv_vert }' is invalid| TO lt_errors.
        ENDIF.

      ENDLOOP.

      IF lt_errors IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_key-%tky ) TO failed-header.
        LOOP AT lt_errors INTO DATA(lv_error) TO 20.      " show first 20 errors
          APPEND VALUE #( %tky = ls_key-%tky
                          %msg = new_message( id       = 'SY'
                                              number   = '002'
                                              v1       = lv_error
                                              severity = if_abap_behv_message=>severity-error ) )
                 TO reported-header.
        ENDLOOP.
        IF lines( lt_errors ) > 20.
          APPEND VALUE #( %tky = ls_key-%tky
                          %msg = new_message( id       = 'SY'
                                              number   = '002'
                                              v1       = |...and { lines( lt_errors ) - 20 } more errors|
                                              severity = if_abap_behv_message=>severity-error ) )
                 TO reported-header.
        ENDIF.
        CONTINUE.                                          " nothing from this file is written
      ENDIF.

      "--- 3. Current lines of this budget
      READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
        ENTITY header BY \_details
          FIELDS ( acctgroup parentdiv vertical )
          WITH VALUE #( ( %tky = ls_key-%tky ) )
        RESULT DATA(lt_lines).

      CLEAR ls_create.
      ls_create-%tky = ls_key-%tky.            " new lines belong to this budget

      "--- 4. Each Excel row: update matching line, otherwise add a new line
      LOOP AT lt_excel INTO DATA(ls_row).

        DATA(lv_row_no) = sy-tabix + 1.        " Excel row number for messages

        IF ls_row IS INITIAL.                  " skip completely empty rows
          CONTINUE.
        ENDIF.

        " Amounts (empty cell = 0)
        TRY.
            lv_q1 = COND #( WHEN ls_row-q1 IS INITIAL THEN 0 ELSE ls_row-q1 ).
            lv_q2 = COND #( WHEN ls_row-q2 IS INITIAL THEN 0 ELSE ls_row-q2 ).
            lv_q3 = COND #( WHEN ls_row-q3 IS INITIAL THEN 0 ELSE ls_row-q3 ).
            lv_q4 = COND #( WHEN ls_row-q4 IS INITIAL THEN 0 ELSE ls_row-q4 ).
          CATCH cx_sy_conversion_error.
            APPEND VALUE #( %tky = ls_key-%tky
                            %msg = new_message( id       = 'SY'
                                                number   = '002'
                                                v1       = |Row { lv_row_no }: Q1-Q4 must be numbers|
                                                severity = if_abap_behv_message=>severity-warning ) )
                   TO reported-header.
            CONTINUE.
        ENDTRY.

        " Existing line with same Account Group + Parent Division + Vertical?
        CLEAR lv_found.
        LOOP AT lt_lines INTO DATA(ls_line).
          IF is_same( iv_stored = ls_line-acctgroup iv_excel = ls_row-acctgroup ) = abap_true
         AND is_same( iv_stored = ls_line-parentdiv iv_excel = ls_row-parentdiv ) = abap_true
         AND is_same( iv_stored = ls_line-vertical  iv_excel = ls_row-vertical  ) = abap_true.
            lv_found = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.

        IF lv_found = abap_true.
          " UPDATE existing line (same line twice in Excel -> last row wins)
          DELETE lt_update WHERE %is_draft = ls_line-%is_draft
                             AND item_uuid = ls_line-item_uuid.
          APPEND VALUE #( %tky   = ls_line-%tky
                          q1     = lv_q1
                          q2     = lv_q2
                          q3     = lv_q3
                          q4     = lv_q4
                          fyrtot = lv_q1 + lv_q2 + lv_q3 + lv_q4 ) TO lt_update.
          lv_updated += 1.
        ELSE.
          " CREATE new line
          lv_cid += 1.
          CLEAR ls_new.
          ls_new-%cid      = |UPL{ lv_cid }|.
          ls_new-%is_draft = ls_key-%is_draft.
          ls_new-acctgroup = to_code( ls_row-acctgroup ).
          ls_new-parentdiv = to_code( ls_row-parentdiv ).
          ls_new-vertical  = to_code( ls_row-vertical ).
          ls_new-q1        = lv_q1.
          ls_new-q2        = lv_q2.
          ls_new-q3        = lv_q3.
          ls_new-q4        = lv_q4.
          ls_new-fyrtot    = lv_q1 + lv_q2 + lv_q3 + lv_q4.
          APPEND ls_new TO ls_create-%target.
          lv_added += 1.
        ENDIF.

      ENDLOOP.

      IF ls_create-%target IS NOT INITIAL.
        APPEND ls_create TO lt_create.
      ENDIF.

      APPEND VALUE #( %tky = ls_key-%tky
                      %msg = new_message( id       = 'SY'
                                          number   = '002'
                                          v1       = |{ lv_updated } lines updated, { lv_added } lines added|
                                          severity = if_abap_behv_message=>severity-success ) )
             TO reported-header.

    ENDLOOP.

    "--- 5. Write everything with EML: updates + new lines in one go
    MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY details
        UPDATE FIELDS ( q1 q2 q3 q4 fyrtot )
        WITH lt_update
      ENTITY header
        CREATE BY \_details
        FIELDS ( acctgroup parentdiv vertical q1 q2 q3 q4 fyrtot )
        WITH lt_create.

  ENDMETHOD.


  METHOD is_same.
    DATA(lv_stored) = to_upper( condense( iv_stored ) ).
    DATA(lv_excel)  = to_upper( condense( iv_excel ) ).
    rv_same = xsdbool( lv_stored = lv_excel
                    OR lv_stored = to_upper( to_code( iv_excel ) ) ).
  ENDMETHOD.

  METHOD to_code.
    rv_code = condense( iv_value ).
    IF rv_code CS ` - `.
      rv_code = condense( substring_before( val = rv_code sub = ` - ` ) ).
    ENDIF.
  ENDMETHOD.

  METHOD togglerelease.

    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
    ENTITY header
    FIELDS ( set_release )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_headers).

    " Flip the flag
    MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
    ENTITY header
    UPDATE FIELDS ( set_release )
    WITH VALUE #( FOR ls_h IN lt_headers
                      ( %tky       = ls_h-%tky
                        set_release = xsdbool( ls_h-set_release = abap_false ) ) )
    FAILED failed
    REPORTED reported.

    " Message for the user
    LOOP AT lt_headers INTO DATA(ls_header).
      APPEND VALUE #( %tky = ls_header-%tky
                      %msg = new_message(
                               id       = 'SY'
                               number   = '002'
                               v1       = COND #( WHEN ls_header-set_release = abap_false
                                                  THEN 'Released-editing locked'
                                                  ELSE 'opened-editing allowed' )
                               severity = if_abap_behv_message=>severity-success ) )
             TO reported-header.
    ENDLOOP.

    " Return the document so the screen and buttons refresh
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #( FOR ls_res IN lt_result
                      ( %tky   = ls_res-%tky
                        %param = CORRESPONDING #( ls_res ) ) ).


  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
    ENTITY header
    FIELDS ( set_release )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_headers).

    result = VALUE #( FOR ls_h IN lt_headers
    LET lv_is_draft = COND #( WHEN ls_h-%is_draft = if_abap_behv=>mk-on
                              THEN abap_true ELSE abap_false )
        lv_released = COND #( WHEN ls_h-set_release = abap_true
                              THEN abap_true ELSE abap_false )
    IN
    ( %tky = ls_h-%tky

      " Locked once released (unchanged)
      %features-%update      = COND #( WHEN lv_released = abap_true
                                       THEN if_abap_behv=>fc-o-disabled
                                       ELSE if_abap_behv=>fc-o-enabled )
      %features-%delete      = COND #( WHEN lv_released = abap_true
                                       THEN if_abap_behv=>fc-o-disabled
                                       ELSE if_abap_behv=>fc-o-enabled )
      %features-%action-edit = COND #( WHEN lv_released = abap_true
                                       THEN if_abap_behv=>fc-o-disabled
                                       ELSE if_abap_behv=>fc-o-enabled )
      %features-%action-uploadexcel = COND #( WHEN lv_released = abap_true
                                              THEN if_abap_behv=>fc-o-disabled
                                              ELSE if_abap_behv=>fc-o-enabled )
      %features-%assoc-_details     = COND #( WHEN lv_released = abap_true
                                              THEN if_abap_behv=>fc-o-disabled
                                              ELSE if_abap_behv=>fc-o-enabled )

      " Disabled when released OR when the instance is a draft
      %features-%action-copybudget = COND #( WHEN lv_released = abap_true OR lv_is_draft = abap_true
                                             THEN if_abap_behv=>fc-o-disabled
                                             ELSE if_abap_behv=>fc-o-enabled )
      %features-%action-setdefault = COND #( WHEN lv_released = abap_true OR lv_is_draft = abap_true
                                             THEN if_abap_behv=>fc-o-disabled
                                             ELSE if_abap_behv=>fc-o-enabled )
      %features-%action-togglerelease    = COND #( WHEN lv_is_draft = abap_true
                                             THEN if_abap_behv=>fc-o-disabled
                                             ELSE if_abap_behv=>fc-o-enabled ) ) ).


  ENDMETHOD.

ENDCLASS.
