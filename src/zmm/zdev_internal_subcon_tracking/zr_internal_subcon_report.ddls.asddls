@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View Entity Internal Subcon Rpt'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_INTERNAL_SUBCON_REPORT
  as select from    ZR_DISPMEMO_CBO as head

    left outer join ZR_DISPMEMO_ITM as itm on head.MenUUID = itm.UUID

    left outer join ZR_DISPMEMO_PRC as prc on  prc.UUID    = head.MenUUID
                                           and prc.ItmUUID = itm.ItmUUID
                                           
     left outer join I_Product       as prd on  prd.Product = itm.Material                                       
                                           

{
 key head.MenUUID,
 key itm.ItmUUID,
 key prc.PrcUUID,
 head.MenoNo,
 head.MemoDate,
 head.VendorName,
 head.Vehicleno,
 head.Remark,
 itm.ItemNo,
 itm.Material,
 itm.UOM,
// @Semantics.quantity.unitOfMeasure: 'UOM'
// itm.Stock,
  cast( itm.Stock     as abap.dec( 13, 2 ) )        as Stock,
  
// @Semantics.quantity.unitOfMeasure: 'UOM'
// itm.IssuedQty,
 cast( itm.IssuedQty as abap.dec( 13, 2 ) )        as IssuedQty,
 
 case prc.ProcessType
        when 'F' then cast( 'Fettling'        as abap.char( 20 ) )
        when 'S' then cast( 'Shot Blasting'   as abap.char( 20 ) )
        when 'R' then cast( 'ReShot Blasting' as abap.char( 20 ) )
        else          cast( ''                as abap.char( 20 ) )
      end                                          as Process,
 
 prc.Contractor,
 prc.UOM as PRCUOM,
 
// @Semantics.quantity.unitOfMeasure: 'PRCUOM'
// prc.Qty,
 cast( prc.Qty as abap.dec( 13, 2 ) )              as Qty,

 prd.WeightUnit,
 
// @Semantics.quantity.unitOfMeasure: 'WeightUnit'
// prd.NetWeight                                     as Weight,
 cast( prd.NetWeight as abap.dec( 13, 3 ) )        as Weight,
 
// @Semantics.quantity.unitOfMeasure: 'WeightUnit'
// cast( cast( prc.Qty       as abap.dec( 13, 2 ) )
//     * cast( prd.NetWeight as abap.dec( 13, 3 ) )
//     as abap.quan( 18, 3 ) )                       as TotalWeight      // Qty x Weight


 cast( cast( prc.Qty       as abap.dec( 13, 2 ) )
     * cast( prd.NetWeight as abap.dec( 13, 3 ) )
     as abap.dec( 18, 3 ) )                        as TotalWeight      // Qty x Weight
 }


