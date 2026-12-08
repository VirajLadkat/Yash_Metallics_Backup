@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View Entity Po Form'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_FINAL_PO_FORM
  as select from           ZI_Purchaseorder_1  as PO1

    left outer to one join ZR_LOGO_INFO        as add     on add.Plant = PO1.Plant
    left outer to one join ZR_TAXRATE_CBO      as TAX     on TAX.Taxcode = PO1.TaxCode
    left outer to one join ZI_SUPPLIER_ADDRESS as _supp   on _supp.Supplier = PO1.Supplier
    
    left outer to one join zdt_formula_cbo as formula  on PO1.Material = formula.material_name
                                                      and PO1.Plant    = formula.plant

    left outer to one join zi_freight_charges  as Freight on  Freight.PurchaseOrder     = PO1.PurchaseOrder
                                                          and Freight.PurchaseOrderItem = PO1.PurchaseOrderItem

  association [0..1] to I_PaymentTermsConditionsText as _Pocond  on  _Pocond.PaymentTerms = PO1.PaymentTerms
                                                                 and _Pocond.Language     = $session.system_language

  association [0..1] to I_PaymentTermsText           as _Potext  on  _Potext.PaymentTerms = PO1.PaymentTerms
                                                                 and _Potext.Language     = $session.system_language

  association [0..1] to I_Product                    as _product on  _product.Product = PO1.Material
  

{
  key PO1.PurchaseOrder,
  key PO1.PurchaseOrderItem,

      add.Plant                           as plantno,
      add.CompanyName,
      add.CompanyAddress,
      add.CompanyGstin,
      add.CompanyPan,
      add.CompanyEmail,
      add.LogoBase64,

      PO1.CreationDate                    as PO_Creation_Date,
      PO1.PurchaseOrderCategory,
      PO1.DocumentCurrency,
      PO1.PurchasingDocumentDeletionCode,
      PO1.Material,
      PO1.ProductName,
      PO1.MaterialType,
      PO1.PurchaseOrderItemText,
      PO1.Plant,
      PO1.CompanyCode,
      PO1.ManualDeliveryAddressID,
      PO1.Subcontractor,
      PO1.SupplierIsSubcontractor,
      PO1.PurchaseOrderQuantityUnit,
      PO1.NetPriceQuantity,
      PO1.RequisitionerName,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      PO1.NetAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      PO1.GrossAmount                     as Net_Amount,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      PO1.OrderQuantity,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      PO1.NetPriceAmount                  as Rate,
      PO1.YY1_AdditionalDescrip1_PDI,
      PO1.TaxCode,
      PO1.PurchaseOrder_1,
      PO1.PurchaseOrderType,
      PO1.CreationDate,
      PO1.CreatedByUser,
      PO1.PurchaseOrderDate,
      PO1.Supplier,
      PO1.PaymentTerms,
      PO1.PricingProcedure,
      PO1.PricingDocument,
      PO1.ValidityStartDate,
      PO1.ValidityEndDate,
//      PO1.YY1_additionalterms_PDH,
//      PO1.YY1_OpertionsCBoMAT_PDI,
      PO1.YY1_CreditDays_PDH,
      PO1.YY1_POValidityDate_PDH,
      PO1.YY1_DISPATCH_CBO_Dis_PDH,
      PO1.YY1_DISPATCH_CBO_SrNo_PDH,
      PO1.ScheduleLineDeliveryDate,
      PO1.DeliveryPeriod,
      PO1.YY1_AdditionalRemark_PDH,
      PO1.YY1_MaterialWeight_PDI,
      PO1.YY1_PoTestCertificate_PDH,
      PO1.YY1_KindAttnd_PDH,
      PO1.YY1_ReferenceDate_PDH,
      PO1.YY1_ReferenceDocument_PDH,

      cast(
        case
          when TAX.Igstrate = '' then '0'
          else replace( TAX.Igstrate, '%', '' )
        end as abap.dec( 5, 2 )
      )                                    as Igstrate,

      cast(
        case
          when TAX.Sgstrate = '' then '0'
          else replace( TAX.Sgstrate, '%', '' )
        end as abap.dec( 5, 2 )
      )                                    as Sgstrate,

      cast(
        case
          when TAX.Cgstrate = '' then '0'
          else replace( TAX.Cgstrate, '%', '' )
        end as abap.dec( 5, 2 )
      )                                    as Cgstrate,

      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast(
        division(
          cast( PO1.NetAmount as abap.dec( 15, 2 ) )
          * cast(
              case
                when TAX.Igstrate = '' then '0'
                else replace( TAX.Igstrate, '%', '' )
              end
            as abap.dec( 5, 2 ) ),
          100, 2
        )
      as abap.curr( 15, 2 ) )             as IgstAmount,

      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast(
        division(
          cast( PO1.NetAmount as abap.dec( 15, 2 ) )
          * cast(
              case
                when TAX.Sgstrate = '' then '0'
                else replace( TAX.Sgstrate, '%', '' )
              end
            as abap.dec( 5, 2 ) ),
          100, 2
        )
      as abap.curr( 15, 2 ) )             as SgstAmount,

      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast(
        division(
          cast( PO1.NetAmount as abap.dec( 15, 2 ) )
          * cast(
              case
                when TAX.Cgstrate = '' then '0'
                else replace( TAX.Cgstrate, '%', '' )
              end
            as abap.dec( 5, 2 ) ),
          100, 2
        )
      as abap.curr( 15, 2 ) )             as CgstAmount,

      Freight.ConditionCurrency,
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.FreightCharges_FVA1,
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.PackingCharges_ZPAC,
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.OtherCharges,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Basic_charges_PMP0,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Agent_Charges_ZAG1,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Agent_Charges_ZAGE,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Carrier_Charges_ZCR1,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Carrier_Charges_ZCRI,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Freight_Weight_ZFGW,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Freight_Weight_FGW1,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Freight_QTY_FQU1,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Freight_QTY_ZFQ1,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Freight_Value_ZFVA,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Freight_Value_FVA1,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.L_U_Charges_ZLU1,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.L_U_Charges_ZLAU,
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Other_charges_ZOT1,
      
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Other_charges_ZOTH,
      
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Packing_charges1_ZPC1,
      
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Port_charges_ZPT1,
      
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      Freight.Port_charges_ZPOT,
      
      
      formula.formula,  
    
      _supp.SupplierName,
      _supp.SupplierFullName,
      _supp.EmailAddress,
      _supp.TaxNumber3,
      _supp.Region,
      _supp.PostalCode,
      _supp.CityName,
      _supp.StreetName,
      _supp.Country,
      _supp.PhoneNumber1,
      _supp.BusinessPartnerPanNumber,
      _supp.StreetPrefixName1,
      _supp.StreetPrefixName2,
      _supp.StreetSuffixName1,
      _supp.StreetSuffixName2,
      _supp.AddressID,
      _supp.AddressPersonID,
      _supp.AddressRepresentationCode,
      _supp.BPIdentificationNumber,
      _supp.DistrictName,
      _supp.Building,
      _supp.HouseNumber,
      _supp.RegionName,

      _product.YY1_AdditionalDescript_PRD as MaterialDescription,
      _Potext.PaymentTermsName,
      _Potext.PaymentTermsDescription
}
//where  PO1.PurchaseOrderType  != 'ZSB1' 
//    and PO1.PurchaseOrderType != 'ZSB1'
//    and PO1.PurchaseOrderType != 'ZSB1'
//    and PO1.PurchaseOrderType != 'ZSB1'
// 
