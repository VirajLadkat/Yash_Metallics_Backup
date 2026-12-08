@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Added Unused CDS for TR Release'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_INT_TRANS as select from 
 I_Plant
 {  
   key Plant
 }
