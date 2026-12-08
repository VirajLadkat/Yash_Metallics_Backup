@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Power Consumption Entry Report'
define view entity ZI_POWERCON_REPORT
  as select from ZR_POWERCON_P

{

  key Plant,
  key Date1,
  key Shift,
  key _Furnaces.Furnace,
      Shiftcode,
      Initialreading,
      Finalreading,
      Totalunit,
      Noofemp,
      Totalmanhr,
      Remark,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat
   
 
}
