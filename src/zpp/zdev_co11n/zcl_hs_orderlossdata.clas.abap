class ZCL_HS_ORDERLOSSDATA definition
  public
  create public .

public section.

  interfaces IF_HTTP_SERVICE_EXTENSION .

   "---------------------------------------
    " Child Structure
    "---------------------------------------
    TYPES: BEGIN OF ty_orderloss_child,
         uuid               TYPE string,
         productionorderno1 TYPE string,
         operationno        TYPE string,
         workcenter         TYPE string,
         cuuid              TYPE string,
         lossname           TYPE string,
         losstime           TYPE string,
         remark             TYPE string,
       END OF ty_orderloss_child.

    TYPES tt_orderloss_child TYPE STANDARD TABLE OF ty_orderloss_child
      WITH NON-UNIQUE KEY productionorderno1 operationno workcenter cuuid.


            "---------------------------------------
            " Parent Structure (Create Payload - POST)
            "---------------------------------------
            TYPES: BEGIN OF ty_orderloss_details,
                     uuid               TYPE string,
                     productionorderno1 TYPE string,
                     operationno        TYPE string,
                     workcenter         TYPE string,
                     confirmationno     TYPE string,
                     confirmationgroup  TYPE string,
                     _orderloss         TYPE tt_orderloss_child,
                   END OF ty_orderloss_details.
                            "---------------------------------------
                            " Confirm Payload (PATCH body) - matches actual traffic:
                            " {"heatno1": "HT5", "Isheatnoconfirmed": true}
                            "---------------------------------------
                            TYPES: BEGIN OF ty_confirm_request,
                                     heatno1           TYPE string,
                                     isheatnoconfirmed TYPE string,
                                   END OF ty_confirm_request.

        protected section.
        private section.
ENDCLASS.



CLASS ZCL_HS_ORDERLOSSDATA IMPLEMENTATION.


  method IF_HTTP_SERVICE_EXTENSION~HANDLE_REQUEST.

      response->set_header_field(
          i_name  = 'Access-Control-Allow-Origin'
          i_value = '*' ).

        response->set_header_field(
          i_name  = 'Access-Control-Allow-Credentials'
          i_value = 'true' ).

        DATA(lv_method) = request->get_method( ).
        "---------------------------------------
        " Create Parent + Child using RAP EML
        "---------------------------------------

    TRY.

        DATA(lv_create_body) = request->get_text( ).
        DATA: ls_req TYPE ty_orderloss_details.

        xco_cp_json=>data->from_string( lv_create_body )->write_to( REF #( ls_req ) ).

        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        DATA: ls_parent TYPE zdt_orderloss_np.

        ls_parent-client             = sy-mandt.
        ls_parent-uuid               = lv_uuid.
        ls_parent-productionorderno1 = ls_req-productionorderno1.
        ls_parent-operationno        = ls_req-operationno.
        ls_parent-workcenter         = ls_req-workcenter.
        ls_parent-confirmationno     = ls_req-confirmationno.
        ls_parent-confirmationgroup  = ls_req-confirmationgroup.


        ls_parent-createdby = sy-uname.
        GET TIME STAMP FIELD ls_parent-createdat.

        ls_parent-lastchangedby = sy-uname.
        GET TIME STAMP FIELD ls_parent-lastchangedat.
        GET TIME STAMP FIELD ls_parent-locallastchangedat.

        MODIFY zdt_orderloss_np FROM @ls_parent.

        IF sy-subrc <> 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'Failed to save parent data' ).
          RETURN.
        ENDIF.

        DATA: ls_child TYPE zdt_orderloss_nc.

        LOOP AT ls_req-_orderloss INTO DATA(ls_req_child).

          CLEAR ls_child.

          ls_child-client             = sy-mandt.
          ls_child-uuid               = lv_uuid.
          ls_child-productionorderno1 = ls_req-productionorderno1.
          ls_child-operationno        = ls_req-operationno.
          ls_child-workcenter         = ls_req-workcenter.

          ls_child-cuuid              = cl_system_uuid=>create_uuid_x16_static( ).

          ls_child-lossname           = ls_req_child-lossname.
          ls_child-losstime           = ls_req_child-losstime.
          ls_child-remark             = ls_req_child-remark.

          ls_child-created_by = sy-uname.
          GET TIME STAMP FIELD ls_child-created_at.

          ls_child-last_changed_by = sy-uname.
          GET TIME STAMP FIELD ls_child-last_changed_at.

          MODIFY zdt_orderloss_nc FROM @ls_child.

          IF sy-subrc <> 0.

            response->set_status( i_code = 400 ).

            response->set_text(
              |Failed to save child record { sy-tabix }|
            ).

            RETURN.

          ENDIF.

        ENDLOOP.

        COMMIT WORK.

        response->set_status( i_code = 201 ).
        response->set_text(  |Order Loss data saved successfully for Production Order { ls_req-productionorderno1 }| ).

      CATCH cx_root INTO DATA(lx_error).

          response->set_status( i_code = 500 ).
          response->set_text( lx_error->get_text( ) ).

        ENDTRY.

  endmethod.
ENDCLASS.
