@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Added unused entity to release TR'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SR_CUSTSALESAREA 
 as select from I_Plant
 { 
   key  Plant,
       PlantName
  }     
