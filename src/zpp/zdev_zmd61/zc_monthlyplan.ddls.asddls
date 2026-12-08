@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Monthly Plan Projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZC_MONTHLYPLAN
  as projection on ZI_MONTHLYPLAN
{
      @EndUserText.label: 'Header ID'
  key Headerid,

      @EndUserText.label: 'Child ID'
  key Childid,

      @EndUserText.label: 'Serial No'
      Serialno1,

      @EndUserText.label: 'Version'
      Version1,

      @EndUserText.label: 'Version Active'
      Versionactive1,

      @EndUserText.label: 'UOM'
      Uom1,

      @EndUserText.label: 'Updated Version'
      Updatedversion1,

      @EndUserText.label: 'Updated Version Date'
      Updatedversiondate1,

      @EndUserText.label: 'Year'
      Year1,

      @EndUserText.label: 'January'
      Month1,

      @EndUserText.label: 'February'
      Month2,

      @EndUserText.label: 'March'
      Month3,

      @EndUserText.label: 'April'
      Month4,

      @EndUserText.label: 'May'
      Month5,

      @EndUserText.label: 'June'
      Month6,

      @EndUserText.label: 'July'
      Month7,

      @EndUserText.label: 'August'
      Month8,

      @EndUserText.label: 'September'
      Month9,

      @EndUserText.label: 'October'
      Month10,

      @EndUserText.label: 'November'
      Month11,

      @EndUserText.label: 'December'
      Month12,

      @EndUserText.label: 'Created At'
      Createdat,

      @EndUserText.label: 'Created By'
      Createdby,

      @EndUserText.label: 'Last Changed By'
      Lastchangedby,

      @EndUserText.label: 'Last Changed At'
      Lastchangedat,

      /* Association */
      _Head : redirected to parent ZC_PP_ZMD61
}
