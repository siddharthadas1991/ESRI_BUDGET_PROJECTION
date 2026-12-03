CLASS lhc_header DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      keys REQUEST requested_features FOR header RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      keys REQUEST requested_authorizations FOR header RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR header RESULT result.

    METHODS validateentry FOR VALIDATE ON SAVE
       keys FOR header~validateentry.

    METHODS togglerelease FOR MODIFY
       keys FOR ACTION header~togglerelease RESULT result.

    METHODS uploadexcel_d1 FOR MODIFY
       keys FOR ACTION header~uploadexcel_d1.

    METHODS uploadexcel_d2 FOR MODIFY
       keys FOR ACTION header~uploadexcel_d2.

    METHODS uploadexcel_d3 FOR MODIFY
       keys FOR ACTION header~uploadexcel_d3.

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

  METHOD get_instance_features.

    READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
    ENTITY header
    FIELDS ( setrelease )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_headersd1).

    DATA lv_setrelease TYPE zorn_rv_dstr_h-setrelease.
    lv_setrelease = VALUE #( lt_headersd1[ 1 ]-setrelease OPTIONAL ).



    result = VALUE #( FOR ls_h1 IN lt_headersd1
      ( %tky = ls_h1-%tky

        %features-%update         = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%delete         = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%action-edit    = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%action-uploadexcel_d1    = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%action-uploadexcel_d2    = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%action-uploadexcel_d3    = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%assoc-_detail1 = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%assoc-_detail2 = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled )
        %features-%assoc-_detail3 = COND #( WHEN ls_h1-setrelease = abap_true
                                            THEN if_abap_behv=>fc-o-disabled
                                            ELSE if_abap_behv=>fc-o-enabled ) ) ).

    IF :lv_setrelease <> abap_true.

      READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
      ENTITY header
      FIELDS ( disttype )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_headers).

      result = VALUE #( FOR ls_h IN lt_headers
        ( %tky = ls_h-%tky
              %features-%assoc-_detail1 = COND #( WHEN ls_h-disttype = 'Normal Division'
                                              THEN if_abap_behv=>fc-o-enabled
                                              ELSE if_abap_behv=>fc-o-disabled )
              %features-%assoc-_detail2 = COND #( WHEN ls_h-disttype = 'Parent Division'
                                              THEN if_abap_behv=>fc-o-enabled
                                              ELSE if_abap_behv=>fc-o-disabled )
              %features-%assoc-_detail3 = COND #( WHEN ls_h-disttype = 'Vertical'
                                              THEN if_abap_behv=>fc-o-enabled
                                              ELSE if_abap_behv=>fc-o-disabled )
             %action-uploadexcel_d1 = COND #( WHEN ls_h-disttype = 'Normal Division'
                                              THEN if_abap_behv=>fc-o-enabled
                                              ELSE if_abap_behv=>fc-o-disabled )
             %action-uploadexcel_d2 = COND #( WHEN ls_h-disttype = 'Parent Division'
                                              THEN if_abap_behv=>fc-o-enabled
                                              ELSE if_abap_behv=>fc-o-disabled )
            %action-uploadexcel_d3 = COND #( WHEN ls_h-disttype = 'Vertical'
                                              THEN if_abap_behv=>fc-o-enabled
                                              ELSE if_abap_behv=>fc-o-disabled )



                                              ) ).

    ENDIF.


  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD validateentry.

    READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
   ENTITY header
   ALL FIELDS
   WITH CORRESPONDING #( keys )
   RESULT DATA(lt_result)
   REPORTED DATA(lt_reported)
   FAILED DATA(lt_failed).

    LOOP AT lt_result INTO DATA(ls_result).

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

        IF ls_result-setrelease = abap_true.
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
                                                    v1       = 'Save not allowed , document is released !!'
                                                    severity = if_abap_behv_message=>severity-error
                                                  )
                                           %element-fiscalyr = if_abap_behv=>mk-on
                                       )
          ).


        ENDIF.

      ENDLOOP.


    ENDMETHOD.

    METHOD togglerelease.

      READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
      ENTITY header
      FIELDS ( setrelease )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_headers).

      " Flip the flag
      MODIFY ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
      ENTITY header
      UPDATE FIELDS ( setrelease )
      WITH VALUE #( FOR ls_h IN lt_headers
                        ( %tky       = ls_h-%tky
                          setrelease = xsdbool( ls_h-setrelease = abap_false ) ) )
      FAILED failed
      REPORTED reported.

      " Message for the user
      LOOP AT lt_headers INTO DATA(ls_header).
        APPEND VALUE #( %tky = ls_header-%tky
                        %msg = new_message(
                                 id       = 'SY'
                                 number   = '002'
                                 v1       = COND #( WHEN ls_header-setrelease = abap_false
                                                    THEN 'Released-editing locked'
                                                    ELSE 'opened-editing allowed' )
                                 severity = if_abap_behv_message=>severity-success ) )
               TO reported-header.
      ENDLOOP.

      " Return the document so the screen and buttons refresh
      READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
        ENTITY header
          ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_result).

      result = VALUE #( FOR ls_res IN lt_result
                        ( %tky   = ls_res-%tky
                          %param = CORRESPONDING #( ls_res ) ) ).


    ENDMETHOD.

    METHOD uploadexcel_d1.

      " Excel layout (SAPUI5 export, sheet 1)
      "   Row 1  = headers, data from row 2
      "   A = Source of Cost | B = Account Group | C = Entity | D = Ratio %
      TYPES: BEGIN OF ty_excel,
               sourcecost TYPE string,   " A  Source of Cost
               acctgroup  TYPE string,   " B  Account Group
               entity     TYPE string,   " C  Entity
               ratio      TYPE string,   " D  Ratio %
             END OF ty_excel.

      DATA lt_excel   TYPE STANDARD TABLE OF ty_excel WITH EMPTY KEY.
      DATA lt_update  TYPE TABLE FOR UPDATE zorn_rv_dstr_h\\detail1.
      DATA lt_create  TYPE TABLE FOR CREATE zorn_rv_dstr_h\\header\_detail1.
      DATA ls_create  TYPE STRUCTURE FOR CREATE zorn_rv_dstr_h\\header\_detail1.
      DATA ls_new     LIKE LINE OF ls_create-%target.
      DATA lv_ratio   TYPE zorn_dt_dstr_d1-ratio_perc.
      DATA lv_found   TYPE abap_boolean.
      DATA lv_cid     TYPE i.
      DATA lv_updated TYPE i.
      DATA lv_added   TYPE i.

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

        "--- 2. Read the Excel: sheet 1, columns A-D, from row 1 (header row is checked below)
        CLEAR lt_excel.
        TRY.
            DATA(lo_sheet) = xco_cp_xlsx=>document->for_file_content( ls_key-%param-_file-attachment
                               )->read_access( )->get_workbook( )->worksheet->at_position( 1 ).

            DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                 )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                 )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                                 )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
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

        "--- 3. Header row must match, so a file with other / moved columns is not loaded wrongly
        DATA(ls_head) = VALUE ty_excel( lt_excel[ 1 ] OPTIONAL ).
        IF to_upper( condense( ls_head-sourcecost ) ) <> 'SOURCE OF COST'
        OR to_upper( condense( ls_head-acctgroup  ) ) <> 'ACCOUNT GROUP'
        OR to_upper( condense( ls_head-entity     ) ) <> 'ENTITY'
        OR to_upper( condense( ls_head-ratio      ) ) <> 'RATIO %'.
          APPEND VALUE #( %tky = ls_key-%tky ) TO failed-header.
          APPEND VALUE #( %tky = ls_key-%tky
                          %msg = new_message_with_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text     = 'Wrong columns. Expected: Source of Cost | Account Group | Entity | Ratio %' ) )
                 TO reported-header.
          CONTINUE.
        ENDIF.
        DELETE lt_excel INDEX 1.                 " drop header -> table line n = Excel row n + 1

        "--- 4. Current lines of this distribution
        READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
          ENTITY header BY \_detail1
            FIELDS ( srcofcost acctgroup entityname )
            WITH VALUE #( ( %tky = ls_key-%tky ) )
          RESULT DATA(lt_lines).

        CLEAR ls_create.
        ls_create-%tky = ls_key-%tky.            " new lines belong to this header

        "--- 5. Each Excel row: update matching line, otherwise add a new line
        LOOP AT lt_excel INTO DATA(ls_row).

          DATA(lv_row_no) = sy-tabix + 1.        " Excel row number for messages

          IF ls_row IS INITIAL.                  " skip completely empty rows
            CONTINUE.
          ENDIF.

          " Ratio % (empty cell = 0, a typed '%' sign is allowed)
          DATA(lv_ratio_txt) = condense( replace( val  = ls_row-ratio
                                                  sub  = '%'
                                                  with = ``
                                                  occ  = 0 ) ).
          TRY.
              lv_ratio = COND #( WHEN lv_ratio_txt IS INITIAL THEN 0
                                 ELSE CONV decfloat34( lv_ratio_txt ) ).
            CATCH cx_sy_conversion_error.
              APPEND VALUE #( %tky = ls_key-%tky
                              %msg = new_message( id       = 'SY'
                                                  number   = '002'
                                                  v1       = |Row { lv_row_no }: Ratio % must be a number|
                                                  severity = if_abap_behv_message=>severity-warning ) )
                     TO reported-header.
              CONTINUE.
          ENDTRY.

          " Existing line with same Source of Cost + Account Group + Entity?
          CLEAR lv_found.
          LOOP AT lt_lines INTO DATA(ls_line).
            IF is_same( iv_stored = ls_line-srcofcost iv_excel = ls_row-sourcecost ) = abap_true
           AND is_same( iv_stored = ls_line-acctgroup  iv_excel = ls_row-acctgroup  ) = abap_true
           AND is_same( iv_stored = ls_line-entityname     iv_excel = ls_row-entity     ) = abap_true.
              lv_found = abap_true.
              EXIT.
            ENDIF.
          ENDLOOP.

          IF lv_found = abap_true.
            " UPDATE existing line (same line twice in Excel -> last row wins)
            DELETE lt_update WHERE %tky = ls_line-%tky.
            APPEND VALUE #( %tky  = ls_line-%tky
                            ratio_perc = lv_ratio ) TO lt_update.
            lv_updated += 1.
          ELSE.
            " CREATE new line
            lv_cid += 1.
            CLEAR ls_new.
            ls_new-%cid       = |UPL{ lv_cid }|.
            ls_new-%is_draft  = ls_key-%is_draft.
            ls_new-srcofcost = to_code( ls_row-sourcecost ).
            ls_new-acctgroup  = to_code( ls_row-acctgroup ).
            ls_new-entityname     = to_code( ls_row-entity ).
            ls_new-ratio_perc      = lv_ratio.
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

      "--- 6. Write everything with EML: updates + new lines in one go
      MODIFY ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
        ENTITY detail1
          UPDATE FIELDS ( ratio_perc )
          WITH lt_update
        ENTITY header
          CREATE BY \_detail1
          FIELDS ( srcofcost acctgroup entityname ratio_perc )
          WITH lt_create.


    ENDMETHOD.

    METHOD uploadexcel_d2.

      " Excel layout (Parent Division - SAPUI5 export, sheet 1)
      "   Row 1  = headers, data from row 2
      "   A = Source of Cost | B = Account Group | C = Division | D = Ratio %
      TYPES: BEGIN OF ty_excel,
               sourcecost TYPE string,   " A  Source of Cost
               acctgroup  TYPE string,   " B  Account Group
               division   TYPE string,   " C  Division
               ratio      TYPE string,   " D  Ratio %
             END OF ty_excel.

      DATA lt_excel   TYPE STANDARD TABLE OF ty_excel WITH EMPTY KEY.
      DATA lt_update  TYPE TABLE FOR UPDATE zorn_rv_dstr_h\\detail2.
      DATA lt_create  TYPE TABLE FOR CREATE zorn_rv_dstr_h\\header\_detail2.
      DATA ls_create  TYPE STRUCTURE FOR CREATE zorn_rv_dstr_h\\header\_detail2.
      DATA ls_new     LIKE LINE OF ls_create-%target.
      DATA lv_ratio   LIKE ls_new-ratio_perc.
      DATA lv_found   TYPE abap_boolean.
      DATA lv_cid     TYPE i.
      DATA lv_updated TYPE i.
      DATA lv_added   TYPE i.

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

        "--- 2. Read the Excel: sheet 1, columns A-D, from row 1 (header row is checked below)
        CLEAR lt_excel.
        TRY.
            DATA(lo_sheet) = xco_cp_xlsx=>document->for_file_content( ls_key-%param-_file-attachment
                               )->read_access( )->get_workbook( )->worksheet->at_position( 1 ).

            DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                 )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                 )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                                 )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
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

        "--- 3. Header row must match (also stops a Normal Division / Vertical file being loaded here)
        DATA(ls_head) = VALUE ty_excel( lt_excel[ 1 ] OPTIONAL ).
        IF to_upper( condense( ls_head-sourcecost ) ) <> 'SOURCE OF COST'
        OR to_upper( condense( ls_head-acctgroup  ) ) <> 'ACCOUNT GROUP'
        OR to_upper( condense( ls_head-division   ) ) <> 'DIVISION'
        OR to_upper( condense( ls_head-ratio      ) ) <> 'RATIO %'.
          APPEND VALUE #( %tky = ls_key-%tky ) TO failed-header.
          APPEND VALUE #( %tky = ls_key-%tky
                          %msg = new_message_with_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text     = 'Wrong columns. Expected: Source of Cost | Account Group | Division | Ratio %' ) )
                 TO reported-header.
          CONTINUE.
        ENDIF.
        DELETE lt_excel INDEX 1.                 " drop header -> table line n = Excel row n + 1

        "--- 4. Current Parent Division lines of this header
        READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
          ENTITY header BY \_detail2
            FIELDS ( srcofcost acctgroup division )
            WITH VALUE #( ( %tky = ls_key-%tky ) )
          RESULT DATA(lt_lines).

        CLEAR ls_create.
        ls_create-%tky = ls_key-%tky.            " new lines belong to this header

        "--- 5. Each Excel row: update matching line, otherwise add a new line
        LOOP AT lt_excel INTO DATA(ls_row).

          DATA(lv_row_no) = sy-tabix + 1.        " Excel row number for messages

          IF ls_row IS INITIAL.                  " skip completely empty rows
            CONTINUE.
          ENDIF.

          " Ratio % (empty cell = 0, a typed '%' sign is allowed)
          DATA(lv_ratio_txt) = condense( replace( val  = ls_row-ratio
                                                  sub  = '%'
                                                  with = ``
                                                  occ  = 0 ) ).
          TRY.
              lv_ratio = COND #( WHEN lv_ratio_txt IS INITIAL THEN 0
                                 ELSE CONV decfloat34( lv_ratio_txt ) ).
            CATCH cx_sy_conversion_error.
              APPEND VALUE #( %tky = ls_key-%tky
                              %msg = new_message( id       = 'SY'
                                                  number   = '002'
                                                  v1       = |Row { lv_row_no }: Ratio % must be a number|
                                                  severity = if_abap_behv_message=>severity-warning ) )
                     TO reported-header.
              CONTINUE.
          ENDTRY.

          " Existing line with same Source of Cost + Account Group + Division?
          CLEAR lv_found.
          LOOP AT lt_lines INTO DATA(ls_line).
            IF is_same( iv_stored = ls_line-srcofcost iv_excel = ls_row-sourcecost ) = abap_true
           AND is_same( iv_stored = ls_line-acctgroup  iv_excel = ls_row-acctgroup  ) = abap_true
           AND is_same( iv_stored = ls_line-division   iv_excel = ls_row-division   ) = abap_true.
              lv_found = abap_true.
              EXIT.
            ENDIF.
          ENDLOOP.

          IF lv_found = abap_true.
            " UPDATE existing line (same line twice in Excel -> last row wins)
            DELETE lt_update WHERE %tky = ls_line-%tky.
            APPEND VALUE #( %tky  = ls_line-%tky
                            ratio_perc = lv_ratio ) TO lt_update.
            lv_updated += 1.
          ELSE.
            " CREATE new line
            lv_cid += 1.
            CLEAR ls_new.
            ls_new-%cid       = |UPLPD{ lv_cid }|.
            ls_new-%is_draft  = ls_key-%is_draft.
            ls_new-srcofcost = to_code( ls_row-sourcecost ).
            ls_new-acctgroup  = to_code( ls_row-acctgroup ).
            ls_new-division   = to_code( ls_row-division ).
            ls_new-ratio_perc      = lv_ratio.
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

      "--- 6. Write everything with EML: updates + new lines in one go
      MODIFY ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
        ENTITY detail2
          UPDATE FIELDS ( ratio_perc )
          WITH lt_update
        ENTITY header
          CREATE BY \_detail2
          FIELDS ( srcofcost acctgroup division ratio_perc )
          WITH lt_create.



    ENDMETHOD.

    METHOD uploadexcel_d3.

      " Excel layout (Vertical - SAPUI5 export, sheet 1)
      "   Row 1  = headers, data from row 2
      "   A = Division | B = Account Group | C = Vertical | D = Ratio %
      TYPES: BEGIN OF ty_excel,
               division  TYPE string,   " A  Division
               acctgroup TYPE string,   " B  Account Group
               vertical  TYPE string,   " C  Vertical
               ratio     TYPE string,   " D  Ratio %
             END OF ty_excel.

      DATA lt_excel   TYPE STANDARD TABLE OF ty_excel WITH EMPTY KEY.
      DATA lt_update  TYPE TABLE FOR UPDATE zorn_rv_dstr_h\\detail3.
      DATA lt_create  TYPE TABLE FOR CREATE zorn_rv_dstr_h\\header\_detail3.
      DATA ls_create  TYPE STRUCTURE FOR CREATE zorn_rv_dstr_h\\header\_detail3.
      DATA ls_new     LIKE LINE OF ls_create-%target.
      DATA lv_ratio   LIKE ls_new-ratio_perc.
      DATA lv_found   TYPE abap_boolean.
      DATA lv_cid     TYPE i.
      DATA lv_updated TYPE i.
      DATA lv_added   TYPE i.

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

        "--- 2. Read the Excel: sheet 1, columns A-D, from row 1 (header row is checked below)
        CLEAR lt_excel.
        TRY.
            DATA(lo_sheet) = xco_cp_xlsx=>document->for_file_content( ls_key-%param-_file-attachment
                               )->read_access( )->get_workbook( )->worksheet->at_position( 1 ).

            DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                 )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                 )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                                 )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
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

        "--- 3. Header row must match (also stops a Normal / Parent Division file being loaded here)
        DATA(ls_head) = VALUE ty_excel( lt_excel[ 1 ] OPTIONAL ).
        IF to_upper( condense( ls_head-division  ) ) <> 'DIVISION'
        OR to_upper( condense( ls_head-acctgroup ) ) <> 'ACCOUNT GROUP'
        OR to_upper( condense( ls_head-vertical  ) ) <> 'VERTICAL'
        OR to_upper( condense( ls_head-ratio     ) ) <> 'RATIO %'.
          APPEND VALUE #( %tky = ls_key-%tky ) TO failed-header.
          APPEND VALUE #( %tky = ls_key-%tky
                          %msg = new_message_with_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text     = 'Wrong columns. Expected: Division | Account Group | Vertical | Ratio %' ) )
                 TO reported-header.
          CONTINUE.
        ENDIF.
        DELETE lt_excel INDEX 1.                 " drop header -> table line n = Excel row n + 1

        "--- 4. Current Vertical lines of this header
        READ ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
          ENTITY header BY \_detail3
            FIELDS ( division acctgroup vertical )
            WITH VALUE #( ( %tky = ls_key-%tky ) )
          RESULT DATA(lt_lines).

        CLEAR ls_create.
        ls_create-%tky = ls_key-%tky.            " new lines belong to this header

        "--- 5. Each Excel row: update matching line, otherwise add a new line
        LOOP AT lt_excel INTO DATA(ls_row).

          DATA(lv_row_no) = sy-tabix + 1.        " Excel row number for messages

          IF ls_row IS INITIAL.                  " skip completely empty rows
            CONTINUE.
          ENDIF.

          " Ratio % (empty cell = 0, a typed '%' sign is allowed)
          DATA(lv_ratio_txt) = condense( replace( val  = ls_row-ratio
                                                  sub  = '%'
                                                  with = ``
                                                  occ  = 0 ) ).
          TRY.
              lv_ratio = COND #( WHEN lv_ratio_txt IS INITIAL THEN 0
                                 ELSE CONV decfloat34( lv_ratio_txt ) ).
            CATCH cx_sy_conversion_error.
              APPEND VALUE #( %tky = ls_key-%tky
                              %msg = new_message( id       = 'SY'
                                                  number   = '002'
                                                  v1       = |Row { lv_row_no }: Ratio % must be a number|
                                                  severity = if_abap_behv_message=>severity-warning ) )
                     TO reported-header.
              CONTINUE.
          ENDTRY.

          " Existing line with same Division + Account Group + Vertical?
          CLEAR lv_found.
          LOOP AT lt_lines INTO DATA(ls_line).
            IF is_same( iv_stored = ls_line-division  iv_excel = ls_row-division  ) = abap_true
           AND is_same( iv_stored = ls_line-acctgroup iv_excel = ls_row-acctgroup ) = abap_true
           AND is_same( iv_stored = ls_line-vertical  iv_excel = ls_row-vertical  ) = abap_true.
              lv_found = abap_true.
              EXIT.
            ENDIF.
          ENDLOOP.

          IF lv_found = abap_true.
            " UPDATE existing line (same line twice in Excel -> last row wins)
            DELETE lt_update WHERE %tky = ls_line-%tky.
            APPEND VALUE #( %tky  = ls_line-%tky
                            ratio_perc = lv_ratio ) TO lt_update.
            lv_updated += 1.
          ELSE.
            " CREATE new line
            lv_cid += 1.
            CLEAR ls_new.
            ls_new-%cid      = |UPLVT{ lv_cid }|.
            ls_new-%is_draft = ls_key-%is_draft.
            ls_new-division  = to_code( ls_row-division ).
            ls_new-acctgroup = to_code( ls_row-acctgroup ).
            ls_new-vertical  = to_code( ls_row-vertical ).
            ls_new-ratio_perc     = lv_ratio.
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

      "--- 6. Write everything with EML: updates + new lines in one go
      MODIFY ENTITIES OF zorn_rv_dstr_h IN LOCAL MODE
        ENTITY detail3
          UPDATE FIELDS ( ratio_perc )
          WITH lt_update
        ENTITY header
          CREATE BY \_detail3
          FIELDS ( division acctgroup vertical ratio_perc )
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

ENDCLASS.

CLASS lhc_detail1 DEFINITION INHERITING FROM cl_abap_behavior_handler.
PRIVATE SECTION.

  METHODS get_instance_features FOR INSTANCE FEATURES
    keys REQUEST requested_features FOR detail1 RESULT result.

ENDCLASS.

CLASS lhc_detail1 IMPLEMENTATION.

METHOD get_instance_features.
ENDMETHOD.

ENDCLASS.

CLASS lhc_detail2 DEFINITION INHERITING FROM cl_abap_behavior_handler.
PRIVATE SECTION.

  METHODS get_instance_features FOR INSTANCE FEATURES
    keys REQUEST requested_features FOR detail2 RESULT result.

ENDCLASS.

CLASS lhc_detail2 IMPLEMENTATION.

METHOD get_instance_features.
ENDMETHOD.

ENDCLASS.

CLASS lhc_detail3 DEFINITION INHERITING FROM cl_abap_behavior_handler.
PRIVATE SECTION.

  METHODS get_instance_features FOR INSTANCE FEATURES
    keys REQUEST requested_features FOR detail3 RESULT result.

ENDCLASS.

CLASS lhc_detail3 IMPLEMENTATION.

METHOD get_instance_features.
ENDMETHOD.

ENDCLASS.
