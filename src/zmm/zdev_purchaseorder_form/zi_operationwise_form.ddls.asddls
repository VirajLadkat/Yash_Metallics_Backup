@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Purhcase Order Form Operationwise Form'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_OPERATIONWISE_FORM
  as select from           ZI_Purchaseorder_1  as PO1

    left outer to one join ZR_LOGO_INFO        as add     on add.Plant = PO1.Plant
    left outer to one join ZR_TAXRATE_CBO      as TAX     on TAX.Taxcode = PO1.TaxCode
    left outer to one join ZI_SUPPLIER_ADDRESS as _supp   on _supp.Supplier = PO1.Supplier

    // Operations saved per PO line item (child of ZR_PURCH_OP_H)
    // One PO item -> 0..n operations, so this join is to-many (no "to one").
    left outer join        ZR_PURCH_OP_I       as ope     on  ope.Pono       = PO1.PurchaseOrder
                                                          and ope.Polineitem = PO1.PurchaseOrderItem
                                                                                                                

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
  // one row per operation -> remaining ZR_PURCH_OP_I key fields
  key ope.UUID,
  key ope.Operationsrno,
  key ope.Operation,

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
      PO1.YY1_CreditDays_PDH,
      PO1.YY1_POValidityDate_PDH,
      PO1.YY1_DISPATCH_CBO_Dis_PDH,
      PO1.YY1_DISPATCH_CBO_SrNo_PDH,
      PO1.ScheduleLineDeliveryDate,
      PO1.DeliveryPeriod,
      PO1.YY1_AdditionalRemark_PDH,
      PO1.YY1_MaterialWeight_PDI,
      PO1.YY1_PoTestCertificate_PDH,

      // Operation fields (per PO line item)
      ope.Material                        as operationsmaterial,
      ope.Operationrate,
      ope.Castingvendor,
      ope.Boringweight,
      ope.UOM                             as OperationUoM,

      cast(
        case
          when TAX.Igstrate = '' then '0'
          else replace( TAX.Igstrate, '%', '' )
        end as abap.dec( 5, 2 )
      )                                   as Igstrate,

      cast(
        case
          when TAX.Sgstrate = '' then '0'
          else replace( TAX.Sgstrate, '%', '' )
        end as abap.dec( 5, 2 )
      )                                   as Sgstrate,

      cast(
        case
          when TAX.Cgstrate = '' then '0'
          else replace( TAX.Cgstrate, '%', '' )
        end as abap.dec( 5, 2 )
      )                                   as Cgstrate,

      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast(
        division(
          cast( PO1.GrossAmount as abap.dec( 15, 2 ) )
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
          cast( PO1.GrossAmount as abap.dec( 15, 2 ) )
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
          cast( PO1.GrossAmount as abap.dec( 15, 2 ) )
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

where
     PO1.PurchaseOrderType = 'ZSB1'
  or PO1.PurchaseOrderType = 'ZSB2'
  or PO1.PurchaseOrderType = 'ZSB3'
  or PO1.PurchaseOrderType = 'ZSB4'
