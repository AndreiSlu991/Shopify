CLASS zcl_badi_del_hu_wt_conf DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES /scwm/if_ex_wt_conf.

  PRIVATE SECTION.
*   WPT-uri pentru care se aplica stergerea HU dupa confirmarea WT la dest. bin.
*   Se adauga/elimina valori din aceasta constanta conform configuratiei.
    CONSTANTS:
      BEGIN OF gc_relevant_procty,
        wpt1 TYPE /scwm/procty VALUE 'Z001',   "< adapteaza la WPT-urile reale
        wpt2 TYPE /scwm/procty VALUE 'Z002',
      END OF gc_relevant_procty.

    METHODS is_relevant_procty
      IMPORTING
        iv_procty        TYPE /scwm/procty
      RETURNING
        VALUE(rv_result) TYPE abap_bool.

    METHODS delete_hu_at_dest_bin
      IMPORTING
        iv_lgnum   TYPE /scwm/lgnum
        iv_huident TYPE /scwm/huident
      RAISING
        /scwm/cx_api_hu.

ENDCLASS.


CLASS zcl_badi_del_hu_wt_conf IMPLEMENTATION.

  METHOD /scwm/if_ex_wt_conf~confirm_wt.
*   Dupa confirmarea WT la destination bin, sterge HU-ul asociat,
*   dar numai pentru WPT-urile configurate in gc_relevant_procty.

    LOOP AT it_conf_wt INTO DATA(ls_conf_wt).

*     Filtru WPT: proceseaza doar tipurile de proces relevante
      CHECK me->is_relevant_procty( ls_conf_wt-procty ) = abap_true.

*     Verifica ca WT este confirmat la destination bin (nltyp/nlpla completate)
      CHECK ls_conf_wt-nltyp IS NOT INITIAL
        AND ls_conf_wt-nlpla IS NOT INITIAL.

*     Verifica ca exista un HU la destinatie
      CHECK ls_conf_wt-nlenr IS NOT INITIAL.

      TRY.
          me->delete_hu_at_dest_bin(
            iv_lgnum   = ls_conf_wt-lgnum
            iv_huident = ls_conf_wt-nlenr ).

        CATCH /scwm/cx_api_hu INTO DATA(lx_hu).
          MESSAGE lx_hu TYPE 'E'
            DISPLAY LIKE 'W'.
      ENDTRY.

    ENDLOOP.

  ENDMETHOD.


  METHOD is_relevant_procty.
*   Returneaza abap_true daca WPT-ul primit este in lista celor relevante.

    DATA(lt_procty) = VALUE /scwm/tt_procty(
      ( gc_relevant_procty-wpt1 )
      ( gc_relevant_procty-wpt2 ) ).

    rv_result = xsdbool( line_exists( lt_procty[ table_line = iv_procty ] ) ).

  ENDMETHOD.


  METHOD delete_hu_at_dest_bin.
*   Sterge HU-ul specificat din depozit dupa confirmarea WT.

    DATA lt_huhdr TYPE /scwm/tt_huhdr_int.

    DATA(lo_hu_gds) = NEW /scwm/cl_hu_gds( ).

*   Citeste header-ul HU pentru a verifica existenta si statusul
    lo_hu_gds->hus_read_int(
      EXPORTING
        iv_lgnum   = iv_lgnum
        iv_huident = iv_huident
      IMPORTING
        et_huhdr   = lt_huhdr ).

    CHECK lt_huhdr IS NOT INITIAL.

    READ TABLE lt_huhdr INTO DATA(ls_huhdr) INDEX 1.

*   Nu sterge HU-uri care au produse neconfirmate
    CHECK ls_huhdr-qdoccat IS INITIAL.

    CALL FUNCTION '/SCWM/HU_DELETE'
      EXPORTING
        iv_lgnum     = iv_lgnum
        iv_huident   = iv_huident
        iv_check_prd = abap_true
      EXCEPTIONS
        not_possible = 1
        OTHERS       = 2.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE /scwm/cx_api_hu
        EXPORTING
          msgty  = 'E'
          msgid  = sy-msgid
          msgno  = sy-msgno
          msgv1  = sy-msgv1
          msgv2  = sy-msgv2
          msgv3  = sy-msgv3
          msgv4  = sy-msgv4.
    ENDIF.

  ENDMETHOD.


ENDCLASS.
