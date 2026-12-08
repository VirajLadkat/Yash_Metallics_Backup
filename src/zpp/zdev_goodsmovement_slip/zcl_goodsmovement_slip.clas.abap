class ZCL_GOODSMOVEMENT_SLIP definition
  public
  create public .

public section.

  interfaces IF_HTTP_SERVICE_EXTENSION .
protected section.
private section.
ENDCLASS.



CLASS ZCL_GOODSMOVEMENT_SLIP IMPLEMENTATION.


  method IF_HTTP_SERVICE_EXTENSION~HANDLE_REQUEST.

   DATA(req) = request->get_form_fields(  ).
    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA companycode TYPE string .
    DATA sundarydocument TYPE string .
    DATA year TYPE string .

     companycode = value #( req[ name = 'companycode' ]-value optional ) .
     sundarydocument = value #( req[ name = 'sundarydocument' ]-value optional ) .
     year = value #( req[ name = 'year' ]-value optional ) .

    TRY.
            DATA(pdf1) = zcl_readpost=>read_posts( companycode = companycode sundarydocument = sundarydocument
                                                                year = year )  .
          CATCH cx_static_check.
            "handle exception
        ENDTRY.

        response->set_text( pdf1 ) .


  endmethod.
ENDCLASS.
