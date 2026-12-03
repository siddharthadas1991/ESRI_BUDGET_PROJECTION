@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Value Help - Ac Group'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'Description'
@ObjectModel.resultSet.sizeCategory: #XS 
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory:   #L,
  dataClass:      #MASTER
}
@Search.searchable: true
define view entity ZORN_VH_ACGRP2
  as select distinct from I_CompanyCode as A
{
      @UI.lineItem: [{ position: 10, importance: #HIGH }]
      @ObjectModel.text.element: [ 'Description' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Code'
  key 'EIC INDIA' as ParentDivision,

      @UI.lineItem: [{ position: 20, importance: #HIGH }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @Semantics.text: true
      @EndUserText.label: 'Description'
  key 'EIC INDIA' as Description
}
union all select distinct from I_CompanyCode as A
{
  key 'EIC US' as ParentDivision,
  key 'EIC US' as Description
}
union all select distinct from I_CompanyCode as A
{
  key 'SWP' as ParentDivision,
  key 'SWP' as Description
} 
