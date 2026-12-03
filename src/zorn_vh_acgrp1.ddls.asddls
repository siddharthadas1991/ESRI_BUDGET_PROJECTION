@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Value Help - Ac Group'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'AccountGroup'
@ObjectModel.resultSet.sizeCategory: #XS 
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory:   #L,
  dataClass:      #MASTER
}
@Search.searchable: true
define view entity ZORN_VH_ACGRP1
  as select distinct from ZORN_RV_AGM1 as A
{  
    @UI.lineItem: [{ position: 10, importance: #HIGH }] 
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Account Group'
  key A.acct_group_l1 as AccountGroup
} 
