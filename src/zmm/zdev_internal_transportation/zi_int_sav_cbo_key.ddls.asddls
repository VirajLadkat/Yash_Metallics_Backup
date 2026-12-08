@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Saved transport lines with numeric item'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_INT_SAV_CBO_KEY
 as select from zdt_int_sav_cbo
{
  key uuid,
      doc_indicator,
      document_no,
      document_year,
      cast( document_item as abap.int4 ) as document_item_num,
      transport_doc_no,
      created_on
}
