CLASS lhc_zorn_rv_agm DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR agm_root
        RESULT result,
      get_instance_authorizations FOR INSTANCE AUTHORIZATION
            keys REQUEST requested_authorizations FOR agm_root RESULT result,
      validateentry FOR VALIDATE ON SAVE
            keys FOR agm_root~validateentry.

ENDCLASS.

CLASS lhc_zorn_rv_agm IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD validateentry.

    READ ENTITIES OF zorn_rv_agm IN LOCAL MODE
    ENTITY agm_root
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result)
    REPORTED DATA(lt_reported)
    FAILED DATA(lt_failed).

    LOOP AT lt_result INTO DATA(ls_result).

      IF ls_result-companycode IS INITIAL.
        APPEND VALUE #( %tky = ls_result-%tky )
        TO failed-agm_root.
        "IS INITAL IS TO CHECK THE NULL OR BLANK VALUE
        reported-agm_root = VALUE #( BASE reported-agm_root
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_IntOr1'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Company Code is Mandatory !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                         %element-companycode = if_abap_behv=>mk-on
                                     )
        ).
      ENDIF.

      SELECT COUNT( * ) FROM zorn_rv_agm WITH PRIVILEGED ACCESS
      WHERE companycode = @ls_result-companycode
      AND sapuuid <> @ls_result-%key-sapuuid
      INTO @DATA(ls_data_count).

      IF ls_data_count > 0.

        APPEND VALUE #( %tky = ls_result-%tky )
        TO failed-agm_root.
        reported-agm_root = VALUE #( BASE reported-agm_root
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_DuplicateC'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Duplicate company code already in system !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                     )
        ).

      ENDIF.










      READ ENTITIES OF zorn_rv_agm IN LOCAL MODE
      ENTITY agm_root BY \_details
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result_details)
      REPORTED DATA(lt_reported_details)
      FAILED DATA(lt_failed_details).

      IF lt_result_details IS INITIAL.
        APPEND VALUE #( %tky = ls_result-%tky )
           TO failed-agm_root.
        "IS INITAL IS TO CHECK THE NULL OR BLANK VALUE
        reported-agm_root = VALUE #( BASE reported-agm_root
                                     (
                                         %tky = ls_result-%tky
                                         %state_area = 'Validate_etails'
                                         %msg = new_message(
                                                  id       = 'SY'
                                                  number   = '002'
                                                  v1       = 'Details can not be empty !!'
                                                  severity = if_abap_behv_message=>severity-error
                                                )
                                         %element-companycode = if_abap_behv=>mk-on
                                     )
        ).

      ENDIF.

      APPEND VALUE #( %tky        = ls_result-%tky
                      %state_area = 'Validate_Duplicate' ) TO reported-agm_root.

      LOOP AT lt_result_details INTO DATA(ls_result_details)
           WHERE h_sap_uuid = ls_result-sapuuid.

        DATA(lv_count) = 0.

*     Count the lines having the same values
        LOOP AT lt_result_details TRANSPORTING NO FIELDS
             WHERE h_sap_uuid    = ls_result_details-h_sap_uuid
               AND gl_account    = ls_result_details-gl_account
               AND acct_group_l1 = ls_result_details-acct_group_l1
               AND acct_group_l2 = ls_result_details-acct_group_l2
               AND acct_group_l3 = ls_result_details-acct_group_l3.
          lv_count = lv_count + 1.
        ENDLOOP.

*     1 = only this line, more than 1 = repeated
        IF lv_count > 1.

          APPEND VALUE #( %tky = ls_result-%tky ) TO failed-agm_root.

          APPEND VALUE #( %tky        = ls_result-%tky
                          %state_area = 'Validate_Duplicate'
                          %msg        = new_message(
                                          id       = 'SY'
                                          number   = '002'
                                          v1       = 'Duplicate lines found !!'
                                          severity = if_abap_behv_message=>severity-error ) )
                 TO reported-agm_root.

          EXIT.   " one error message is enough
        ENDIF.

      ENDLOOP.
    ENDLOOP.



  ENDMETHOD.


ENDCLASS.
