@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - Budget Detail'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZORN_PV_BUDGET_D as projection on ZORN_RV_BUDGET_D
{
    key item_uuid,
    key h_sap_uuid,
    Line_No, 
    AcctGroup,
    ParentDiv,
    Vertical,
    Q1,
    Q2,
    Q3,
    Q4,
    FYrTot,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    LocalLastChangedAt, 
    /* Associations */
    _Header : redirected to parent ZORN_PV_BUDGET_H
}
