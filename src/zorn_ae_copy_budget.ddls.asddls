@EndUserText.label: 'Abstract Entity - Budget'
define abstract entity ZORN_AE_COPY_BUDGET
{
  @EndUserText.label: 'Type'
  @Consumption.valueHelpDefinition: [{ entity : { name: 'ZORN_VH_BUD_PRJ' , element: 'Code' } }]
  BudgProj  : abap.char(10); // same data element as BudgProj
  @EndUserText.label: 'Fiscal Year'
  @Consumption.valueHelpDefinition: [{ entity : { name: 'ZORN_VH_FISCALYR' , element: 'FiscalYear' } }]
  FiscalYr  : abap.numc(4);  // use the same data element as FiscalYr in your header
  @EndUserText.label: 'Budget Version'
  BudgetVer : abap.char(10); // same data element as BudgetVer

  @EndUserText.label: 'Mark up % (Optional)'
  MarkPerc  : abap.dec( 16, 2 ); // same data element as BudgetVer

}
