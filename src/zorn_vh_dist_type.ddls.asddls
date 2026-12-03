@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Value Help - Distribution Type'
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
define view entity ZORN_VH_DIST_TYPE
  as select distinct from I_CompanyCode as A
{
      @UI.lineItem: [{ position: 10, importance: #HIGH }]
      @ObjectModel.text.element: [ 'Description' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Code'
  key 'Parent Division' as Code,

      @UI.lineItem: [{ position: 20, importance: #HIGH }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @Semantics.text: true
      @EndUserText.label: 'Description'
  key 'Parent Division' as Description
}
union all select distinct from I_CompanyCode as A
{
  key 'Normal Division' as Code,
  key 'Normal Division' as Description
}
union all select distinct from I_CompanyCode as A
{
  key 'Vertical' as Code,
  key 'Vertical' as Description
} 
