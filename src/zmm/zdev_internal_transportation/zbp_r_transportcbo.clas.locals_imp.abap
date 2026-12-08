*CLASS LHC_ZR_TRANSPORTCBO DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
*  PRIVATE SECTION.
*    METHODS:
*      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
*        IMPORTING
*           REQUEST requested_authorizations FOR ZrTransportcbo
*        RESULT result.
*ENDCLASS.
*
*CLASS LHC_ZR_TRANSPORTCBO IMPLEMENTATION.
*  METHOD GET_GLOBAL_AUTHORIZATIONS.
*  ENDMETHOD.
*ENDCLASS.
*

CLASS lhc_zrtransportcbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ZrTransportcbo RESULT result.

    METHODS setDefaults FOR DETERMINE ON MODIFY
      IMPORTING keys FOR ZrTransportcbo~setDefaults.

    METHODS validateMandatory FOR VALIDATE ON SAVE
      IMPORTING keys FOR ZrTransportcbo~validateMandatory.

    METHODS validatePriceBasis FOR VALIDATE ON SAVE
      IMPORTING keys FOR ZrTransportcbo~validatePriceBasis.

    METHODS validateDuplicate FOR VALIDATE ON SAVE
      IMPORTING keys FOR ZrTransportcbo~validateDuplicate.

ENDCLASS.

CLASS lhc_zrtransportcbo IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  "----------------------------------------------------------------
  " Defaults for a new route: active, INR
  "----------------------------------------------------------------
  METHOD setDefaults.

    READ ENTITIES OF zr_transportcbo IN LOCAL MODE
      ENTITY ZrTransportcbo
        FIELDS ( IsActive Currency )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_routes).

    MODIFY ENTITIES OF zr_transportcbo IN LOCAL MODE
      ENTITY ZrTransportcbo
        UPDATE FIELDS ( IsActive Currency )
        WITH VALUE #( FOR ls IN lt_routes
                      ( %tky     = ls-%tky
                        IsActive = abap_true
                        Currency = COND #( WHEN ls-Currency IS INITIAL THEN 'INR' ELSE ls-Currency ) ) ).

  ENDMETHOD.

  "----------------------------------------------------------------
  " Route From, Route To, Price, Price Basis are required
  "----------------------------------------------------------------
  METHOD validateMandatory.

    READ ENTITIES OF zr_transportcbo IN LOCAL MODE
      ENTITY ZrTransportcbo
        FIELDS ( RouteFrom RouteTo Price PriceBasis )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_routes).

    LOOP AT lt_routes ASSIGNING FIELD-SYMBOL(<ls>).

      APPEND VALUE #( %tky = <ls>-%tky %state_area = 'MANDATORY' ) TO reported-zrtransportcbo.

      DATA(lv_missing) = ||.
      IF <ls>-RouteFrom IS INITIAL.  lv_missing = |{ lv_missing } Route From,|.  ENDIF.
      IF <ls>-RouteTo IS INITIAL.    lv_missing = |{ lv_missing } Route To,|.    ENDIF.
      IF <ls>-Price IS INITIAL.      lv_missing = |{ lv_missing } Price,|.       ENDIF.
      IF <ls>-PriceBasis IS INITIAL. lv_missing = |{ lv_missing } Price Basis,|. ENDIF.

      IF lv_missing IS NOT INITIAL.
        APPEND VALUE #( %tky = <ls>-%tky ) TO failed-zrtransportcbo.
        APPEND VALUE #( %tky        = <ls>-%tky
                        %state_area = 'MANDATORY'
                        %msg        = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text     = |Required:{ substring( val = lv_missing len = strlen( lv_missing ) - 1 ) }| ) )
          TO reported-zrtransportcbo.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  "----------------------------------------------------------------
  " Price Basis must be KG / TON / PC (same keys as the transport page)
  "----------------------------------------------------------------
  METHOD validatePriceBasis.

    READ ENTITIES OF zr_transportcbo IN LOCAL MODE
      ENTITY ZrTransportcbo
        FIELDS ( PriceBasis )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_routes).

    LOOP AT lt_routes ASSIGNING FIELD-SYMBOL(<ls>).

      APPEND VALUE #( %tky = <ls>-%tky %state_area = 'PRICE_BASIS' ) TO reported-zrtransportcbo.

      CHECK <ls>-PriceBasis IS NOT INITIAL.   " empty is handled by validateMandatory

      IF <ls>-PriceBasis <> 'KG' AND <ls>-PriceBasis <> 'TON' AND <ls>-PriceBasis <> 'PC'.
        APPEND VALUE #( %tky = <ls>-%tky ) TO failed-zrtransportcbo.
        APPEND VALUE #( %tky                = <ls>-%tky
                        %state_area         = 'PRICE_BASIS'
                        %element-PriceBasis = if_abap_behv=>mk-on
                        %msg                = new_message_with_text(
                                                severity = if_abap_behv_message=>severity-error
                                                text     = |Price Basis must be KG, TON or PC| ) )
          TO reported-zrtransportcbo.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  "----------------------------------------------------------------
  " Route From + Route To + Price Basis must be unique
  "----------------------------------------------------------------
  METHOD validateDuplicate.

    READ ENTITIES OF zr_transportcbo IN LOCAL MODE
      ENTITY ZrTransportcbo
        FIELDS ( RouteFrom RouteTo PriceBasis )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_routes).

    LOOP AT lt_routes ASSIGNING FIELD-SYMBOL(<ls>).

      APPEND VALUE #( %tky = <ls>-%tky %state_area = 'DUPLICATE' ) TO reported-zrtransportcbo.

      CHECK <ls>-RouteFrom IS NOT INITIAL AND <ls>-RouteTo IS NOT INITIAL AND <ls>-PriceBasis IS NOT INITIAL.

      " check against saved (active) routes, excluding this same record
      SELECT SINGLE @abap_true
        FROM zdt_transportcbo
        WHERE route_from  = @<ls>-RouteFrom
          AND route_to    = @<ls>-RouteTo
          AND price_basis = @<ls>-PriceBasis
          AND uuid       <> @<ls>-UUID
        INTO @DATA(lv_exists).

      IF lv_exists = abap_true.
        APPEND VALUE #( %tky = <ls>-%tky ) TO failed-zrtransportcbo.
        APPEND VALUE #( %tky               = <ls>-%tky
                        %state_area        = 'DUPLICATE'
                        %element-RouteFrom = if_abap_behv=>mk-on
                        %element-RouteTo   = if_abap_behv=>mk-on
                        %msg               = new_message_with_text(
                                               severity = if_abap_behv_message=>severity-error
                                               text     = |Route { <ls>-RouteFrom } → { <ls>-RouteTo } ({ <ls>-PriceBasis }) already exists| ) )
          TO reported-zrtransportcbo.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
