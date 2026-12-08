@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Job Work Challan'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_JOB_WORK_CHALLAN
  as select from    I_DeliveryDocumentItem as DeliveryDocumentItem

    left outer join I_DeliveryDocument     as DeliveryDoc on DeliveryDoc.DeliveryDocument = DeliveryDocumentItem.DeliveryDocument

    left outer join ZI_ADDRESS_2           as shiptoparty on  shiptoparty.BusinessPartner = DeliveryDoc.ShipToParty
                                                          and shiptoparty.Customer        = DeliveryDoc.ShipToParty

    left outer join I_ProductPlantIntlTrd  as prodplant   on  prodplant.Plant   = DeliveryDocumentItem.Plant
                                                          and prodplant.Product = DeliveryDocumentItem.Product

    left outer join I_Product              as Product     on Product.Product = DeliveryDocumentItem.Product

    left outer join ZR_LOGO_INFO           as logo        on logo.Plant = DeliveryDocumentItem.Plant

    left outer join ZR_WORKORD_CBO         as cbo         on  cbo.NonValuatedMaterial  =       DeliveryDocumentItem.Product
                                                          and cbo.Plant                =       DeliveryDocumentItem.Plant
                                                          and DeliveryDoc.CreationDate between cbo.Workvalidfrom and cbo.Workvalidto
    
//    left outer join ZI_OutbDeliveryData as eway on eway.OutboundDelivery = deliverydoc.DeliveryDocument

  left outer join ZI_SUBCONEWB_DETAILS as eway  on DeliveryDocumentItem.DeliveryDocument = eway.Invoice
  
  left outer join ZI_SUBCONEWB_CANCEL    as ewbcancel  on  ewbcancel.Invoice    = eway.Invoice
                                                       and ewbcancel.Ewaybillno = eway.SCEWayBillNo
                                                       
   left outer join ZI_OUTBDELIVERYITEM_DATA as Rate on Rate.OutboundDelivery =   DeliveryDocumentItem.DeliveryDocument
                                                       and Rate.OutboundDeliveryItem  =  DeliveryDocumentItem.DeliveryDocumentItem                                            
                         

{
  key DeliveryDocumentItem.DeliveryDocument       as challan,
  key DeliveryDocumentItem.DeliveryDocumentItem   as challanitem,
      DeliveryDocumentItem.Plant                 as  ChallanPlant,

      logo.Plant,
      logo.CompanyCode,
      logo.CompanyName,
      logo.CompanyAddress,
      logo.CompanyGstin,
      logo.CompanyPan,
      logo.CompanyEmail,
      logo.LogoBase64,
     
      DeliveryDoc.CreationDate                    as ChallanDate,
      DeliveryDoc.ShipToParty                     as Customer,

      shiptoparty.OrganizationName1,
      shiptoparty.OrganizationName2,
      shiptoparty.OrganizationName3,
      shiptoparty.BPTaxNumber                     as CustomerGSTINNo,
      shiptoparty.HouseNumber,
      shiptoparty.EmailAddress,
      shiptoparty.StreetName,
      shiptoparty.StreetPrefixName1,
      shiptoparty.StreetPrefixName2,
      shiptoparty.StreetSuffixName1,
      shiptoparty.StreetSuffixName2,
      shiptoparty.Region,
      shiptoparty.Country,
      shiptoparty.CityName,
      shiptoparty.DistrictName,
      shiptoparty.PostalCode,
      prodplant.ConsumptionTaxCtrlCode            as HSN,

      DeliveryDoc.ActualGoodsMovementTime         as JWPREPTIME,
      DeliveryDoc.YY1_VechicleNo_DLH,
      DeliveryDoc.YY1_ModeofDispatch_DLH,
//      DeliveryDocumentItem.Product,
      DeliveryDocumentItem.DeliveryDocumentItemText as Product,
      DeliveryDocumentItem.DeliveryQuantityUnit,


      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      cast(
        case when DeliveryDoc.YY1_JobWorkType_DLH = 'JW_Sale'
             then DeliveryDocumentItem.ActualDeliveryQuantity
             else cast( 0 as abap.dec( 13, 3 ) )
        end as abap.dec( 13, 3 )
      )                                           as OKQty,

      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      cast(
        case when DeliveryDoc.YY1_JobWorkType_DLH = 'JW_MR'
             then DeliveryDocumentItem.ActualDeliveryQuantity
             else cast( 0 as abap.dec( 13, 3 ) )
        end as abap.dec( 13, 3 )
      )                                           as MRQty,

      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      cast(
        case when DeliveryDoc.YY1_JobWorkType_DLH = 'JW_CR'
             then DeliveryDocumentItem.ActualDeliveryQuantity
             else cast( 0 as abap.dec( 13, 3 ) )
        end as abap.dec( 13, 3 )
      )                                           as CRQty,

      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      cast(
        case when DeliveryDoc.YY1_JobWorkType_DLH = 'JW_As_Cast'
             then DeliveryDocumentItem.ActualDeliveryQuantity
             else cast( 0 as abap.dec( 13, 3 ) )
        end as abap.dec( 13, 3 )
      )                                           as ASCASTQty,


      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      DeliveryDocumentItem.ActualDeliveryQuantity as TotalQty,

      DeliveryDoc.YY1_Remark_DLH                  as Remark,

      Product.WeightUnit,
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      Product.NetWeight                           as ItemNetWeight,

      cbo.WorkOrderNo,
      cbo.WorkOrderDate,
      
      case 
           when ewbcancel.Ewaybillno is null 
      then eway.SCEWayBillNo
           else ''
      end as   SCEWayBillNo,
      
      eway.SCEWBDate as validfrom,
      eway.SCEWBValidDate as validto,

     @Semantics.amount.currencyCode: 'YY1_RatePcs_DLIC'
      Rate.YY1_RatePcs_DLI,
      Rate.YY1_RatePcs_DLIC,
      Rate.YY1_Tax_DLI,

      Rate.Price,
      Rate.NetItemPrice,
      Rate.TaxRate,
      Rate.CGSTRate,
      Rate.SGSTRate,
      Rate.IGSTRate,

      // CGSTAmount = (CGSTRate * NetItemPrice) / 100
      cast(
        division(
          Rate.CGSTRate * Rate.NetItemPrice,
          100, 2
        ) as abap.dec(15, 2)
      )                                 as CGSTAmount,

      // SGSTAmount = (SGSTRate * NetItemPrice) / 100
      cast(
        division(
          Rate.SGSTRate * Rate.NetItemPrice,
          100, 2
        ) as abap.dec(15, 2)
      )                                 as SGSTAmount,

      cast( 0.00 as abap.dec( 15, 2 ) ) as IGSTAmount

// 

}

where
  DeliveryDoc.DeliveryDocumentType = 'LO'
