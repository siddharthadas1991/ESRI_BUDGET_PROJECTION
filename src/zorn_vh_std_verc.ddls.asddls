@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Value Help - Standard Vertical'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'Code'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory:   #L,
  dataClass:      #MASTER
}
@Search.searchable: true
define view entity ZORN_VH_STD_VERC
  as select from I_CustomFieldCodeListText as A
  inner join I_CustomFieldCodeListValue as B on A.CustomFieldID = B.CustomFieldID and A.Code = B.Code 
{
      @UI.lineItem: [{ position: 10, importance: #HIGH }]
      @ObjectModel.text.element: [ 'Description' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key cast(A.Code as abap.char(60)) as Code,

      @UI.lineItem: [{ position: 20, importance: #HIGH }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @Semantics.text: true
   key A.Description as Description
}
where
      A.CustomFieldID = 'YY1_ESRIVERTICAL'
  and A.Language      = 'E'  
  and B.IsDisabled <> 'X'
