CLASS lhc_details DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES tt_header_keys TYPE TABLE FOR READ IMPORT zorn_rv_budget_h\\header.

    METHODS setdefaultlineid FOR DETERMINE ON MODIFY
       keys FOR details~setdefaultlineid.
    METHODS get_instance_features FOR INSTANCE FEATURES
      keys REQUEST requested_features FOR details RESULT result.
    METHODS clearvertical FOR DETERMINE ON MODIFY
       keys FOR details~clearvertical.
    METHODS calculate FOR DETERMINE ON MODIFY
       keys FOR details~calculate.
    METHODS recalcondelete FOR DETERMINE ON MODIFY
       keys FOR details~recalcondelete.

    METHODS update_header_totals
      IMPORTING it_headers TYPE tt_header_keys.

ENDCLASS.

CLASS lhc_details IMPLEMENTATION.

  METHOD setdefaultlineid.
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
    ENTITY details
    FIELDS ( parentdiv )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_details).

    result = VALUE #(
        FOR ls_detail IN lt_details
        (
            %tky = ls_detail-%tky
            %features-%field-vertical =
                COND #(
                    WHEN ls_detail-parentdiv <> 'SWP'
                    THEN if_abap_behv=>fc-f-read_only
                    ELSE if_abap_behv=>fc-f-unrestricted
                )
        )
    ).


  ENDMETHOD.

  METHOD clearvertical.

    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
    ENTITY details
      FIELDS ( parentdiv vertical )
      WITH CORRESPONDING #( keys )
    RESULT DATA(lt_details).

  " Keep only NON-SWP lines that still carry a vertical
  DELETE lt_details WHERE parentdiv = 'SWP' OR vertical IS INITIAL.
  CHECK lt_details IS NOT INITIAL.

  MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
    ENTITY details
      UPDATE FIELDS ( vertical )
      WITH VALUE #( FOR ls_detail IN lt_details
                    ( %tky     = ls_detail-%tky
                      vertical = '' ) ).


  ENDMETHOD.

  METHOD calculate.

    "--- 1. Line level: Fiscal Year Total = Q1 + Q2 + Q3 + Q4
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY details
        FIELDS ( q1 q2 q3 q4 )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_changed).

    MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY details
        UPDATE FIELDS ( fyrtot )
        WITH VALUE #( FOR chg IN lt_changed
                      ( %tky   = chg-%tky
                        fyrtot = chg-q1 + chg-q2 + chg-q3 + chg-q4 ) ).

    "--- 2. Get the parent header(s) of the changed lines (via association!)
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY details BY \_header
        FIELDS ( sapuuid )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_headers).

*    SORT lt_headers BY %is_draft sapuuid.
*    DELETE ADJACENT DUPLICATES FROM lt_headers COMPARING %is_draft sapuuid.
    CHECK lt_headers IS NOT INITIAL.

    "--- 3. Read ALL lines of those headers and sum each quarter
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header BY \_details
        FIELDS ( h_sap_uuid q1 q2 q3 q4 )
        WITH CORRESPONDING #( lt_headers )
      RESULT DATA(lt_lines).

    DATA lt_header_upd TYPE TABLE FOR UPDATE zorn_rv_budget_h\\header.
    DATA ls_header_upd TYPE STRUCTURE FOR UPDATE zorn_rv_budget_h\\header.

    LOOP AT lt_headers INTO DATA(ls_header).

      ls_header_upd = VALUE #( %tky = ls_header-%tky ).   " resets totals per header

      LOOP AT lt_lines INTO DATA(ls_line)
           WHERE h_sap_uuid = ls_header-sapuuid
             AND %is_draft  = ls_header-%is_draft.
        ls_header_upd-q1tot += ls_line-q1.
        ls_header_upd-q2tot += ls_line-q2.
        ls_header_upd-q3tot += ls_line-q3.
        ls_header_upd-q4tot += ls_line-q4.
      ENDLOOP.

      ls_header_upd-fiscalyrtot = ls_header_upd-q1tot + ls_header_upd-q2tot
                                + ls_header_upd-q3tot + ls_header_upd-q4tot.

      APPEND ls_header_upd TO lt_header_upd.
    ENDLOOP.

    "--- 4. Write Q1–Q4 totals and Fiscal Year Total to the header
    MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        UPDATE FIELDS ( q1tot q2tot q3tot q4tot fiscalyrtot )
        WITH lt_header_upd.


  ENDMETHOD.

  METHOD recalcondelete.

    " The deleted rows can't be READ anymore, but they are still in the
    " database table until this request ends -> look up their header there.
    DATA lt_header_keys TYPE tt_header_keys.
    DATA lv_parent      TYPE zorn_dt_budget_d-h_sap_uuid.

    LOOP AT keys INTO DATA(ls_key).

      CLEAR lv_parent.

      IF ls_key-%is_draft = if_abap_behv=>mk-on.
        " Row deleted while editing (normal case in the Fiori app)
        SELECT SINGLE FROM zorn_dt_bud_d_d
          FIELDS h_sap_uuid
          WHERE item_uuid = @ls_key-item_uuid
          INTO @lv_parent.
      ELSE.
        " Row deleted directly from saved data (e.g. via API)
        SELECT SINGLE FROM zorn_dt_budget_d
          FIELDS h_sap_uuid
          WHERE item_uuid = @ls_key-item_uuid
          INTO @lv_parent.
      ENDIF.

      IF lv_parent IS NOT INITIAL.
        APPEND VALUE #( %is_draft = ls_key-%is_draft
                        sapuuid   = lv_parent ) TO lt_header_keys.
      ENDIF.

    ENDLOOP.

    update_header_totals( lt_header_keys ).

  ENDMETHOD.


  METHOD update_header_totals.

    CHECK it_headers IS NOT INITIAL.

    " Only headers that still exist (skips the case where the whole document is deleted)
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        FIELDS ( sapuuid )
        WITH CORRESPONDING #( it_headers )
      RESULT DATA(lt_headers).

    SORT lt_headers BY %is_draft sapuuid.
    DELETE ADJACENT DUPLICATES FROM lt_headers COMPARING %is_draft sapuuid.
    CHECK lt_headers IS NOT INITIAL.

    " Read all REMAINING rows of these headers
    READ ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header BY \_details
        FIELDS ( h_sap_uuid q1 q2 q3 q4 )
        WITH CORRESPONDING #( lt_headers )
      RESULT DATA(lt_lines).

    DATA lt_header_upd TYPE TABLE FOR UPDATE zorn_rv_budget_h\\header.
    DATA ls_header_upd TYPE STRUCTURE FOR UPDATE zorn_rv_budget_h\\header.

    LOOP AT lt_headers INTO DATA(ls_header).

      ls_header_upd = VALUE #( %tky = ls_header-%tky ).   " start from zero

      LOOP AT lt_lines INTO DATA(ls_line)
           WHERE h_sap_uuid = ls_header-sapuuid
             AND %is_draft  = ls_header-%is_draft.
        ls_header_upd-q1tot += ls_line-q1.
        ls_header_upd-q2tot += ls_line-q2.
        ls_header_upd-q3tot += ls_line-q3.
        ls_header_upd-q4tot += ls_line-q4.
      ENDLOOP.

      ls_header_upd-fiscalyrtot = ls_header_upd-q1tot + ls_header_upd-q2tot
                                + ls_header_upd-q3tot + ls_header_upd-q4tot.

      APPEND ls_header_upd TO lt_header_upd.

    ENDLOOP.

    MODIFY ENTITIES OF zorn_rv_budget_h IN LOCAL MODE
      ENTITY header
        UPDATE FIELDS ( q1tot q2tot q3tot q4tot fiscalyrtot )
        WITH lt_header_upd.

  ENDMETHOD.

ENDCLASS.
