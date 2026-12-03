CLASS lhc_agm1_root DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS setdefaultlineid FOR DETERMINE ON MODIFY
       keys FOR agm1_root~setdefaultlineid.
    METHODS get_gl_desc_name FOR DETERMINE ON MODIFY
       keys FOR agm1_root~get_gl_desc_name.


ENDCLASS.

CLASS lhc_agm1_root IMPLEMENTATION.

  METHOD setdefaultlineid.

    READ ENTITIES OF zorn_rv_agm IN LOCAL MODE
    ENTITY agm_root BY \_details
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result)
    REPORTED DATA(lt_reported)
    FAILED DATA(lt_failed).

    " Initialize counter with total count of result entries
    DATA(counter) = lines( lt_result )  * 1.
    DATA(lineid) = 1.
    LOOP AT lt_result INTO DATA(ls_entity).

      " Update entity with default value using MODIFY ENTITIES
      IF   ls_entity-line_no IS INITIAL. " in case of create operation
        ls_entity-line_no = counter.
        DATA(lv_revgl_lineid) = CONV i( ls_entity-line_no ).
        DATA(lv_revgl_lineid_s) = CONV string( lv_revgl_lineid ).

        MODIFY ENTITIES OF zorn_rv_agm IN LOCAL MODE ENTITY agm1_root
          UPDATE FIELDS ( line_no )
          WITH VALUE #( ( %tky = ls_entity-%tky
                          line_no = lv_revgl_lineid_s
                           ) ).
        EXIT.
      ELSEIF counter = lv_revgl_lineid_s.
        EXIT.

      ELSE. "in case of delete operation
        ls_entity-line_no = lineid.
        DATA(lv_revgl_lineid2) = CONV i( ls_entity-line_no ).
        DATA(lv_revgl_lineid2_s) = CONV string( lv_revgl_lineid2 ).
        MODIFY ENTITIES OF zorn_rv_agm IN LOCAL MODE ENTITY agm1_root
          UPDATE FIELDS ( line_no )
          WITH VALUE #( ( %tky = ls_entity-%tky
                          line_no = lv_revgl_lineid2_s ) ).

      ENDIF.
      " increment counter
      lineid = lineid + 1.

    ENDLOOP.


  ENDMETHOD.

  METHOD get_gl_desc_name.

    READ ENTITIES OF zorn_rv_agm IN LOCAL MODE
    ENTITY agm1_root
    FIELDS ( gl_account )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_header).

    LOOP AT lt_header INTO DATA(ls_header).

      DATA(lv_sc) = ls_header-gl_account.

      SELECT glaccountlongname FROM zorn_vh_glac WHERE glaccount = @lv_sc
      INTO TABLE @DATA(lv_dt_line).


      LOOP AT lv_dt_line INTO DATA(ls_dt_line).

        " Update same entity
        MODIFY ENTITIES OF zorn_rv_agm IN LOCAL MODE
         ENTITY agm1_root
         UPDATE FIELDS ( gl_description )
         WITH VALUE #(
           ( %tky = ls_header-%tky
             gl_description   = ls_dt_line-glaccountlongname
             %control-gl_description = if_abap_behv=>mk-on
           )
       ).

      ENDLOOP.

    ENDLOOP.



  ENDMETHOD.


ENDCLASS.
