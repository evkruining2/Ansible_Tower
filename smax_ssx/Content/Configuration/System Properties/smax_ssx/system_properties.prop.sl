########################################################################################################################
#!!
#! @system_property smax_url: The base SMAX REST api endpoint
#! @system_property oo_rest_url: The base OO REST api endpoint
#! @system_property username: The OO integration userID
#! @system_property password: The OO integration userID password
#! @system_property tenant_id: The SMAX/AC tenantID
#!!#
########################################################################################################################
namespace: smax_ssx
properties:
  - smax_url:
      value: 'https://eu3-smax.saas.microfocus.com'
      sensitive: false
  - oo_rest_url:
      value: 'https://oo.eu3-smax.saas.microfocus.com/oo/rest/v1'
      sensitive: false
  - username:
      value: ekruining@opentext.com
      sensitive: false
  - password:
      value: 'Opsware123!'
      sensitive: true
  - tenant_id:
      value: '344974513'
      sensitive: false
