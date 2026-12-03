@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection of AGM1'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZORN_PV_AGM1 as projection on ZORN_RV_AGM1
{
    key item_uuid,
    key h_sap_uuid,
    Line_No,
    acct_group_l1,
    acct_group_l2,
    acct_group_l3,
    gl_account,
    gl_description,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    LocalLastChangedAt,
    /* Associations */
    _Header : redirected to parent ZORN_PV_AGM
}
