# Upgrade Notes

This document collects relevant upgrade notes for the plugins included in this
image. It focuses on breaking changes and actions that may be needed when
upgrading an existing NetBox installation. It is not intended to duplicate the
complete release notes of each plugin.

Validation on a separate test system is optional. If performed, record the
scope and result under the relevant plugin.

## NetBox 4.7

The following notes cover the plugin version updates prepared for NetBox 4.7.

### netbox-topology-views 5.0.3

**Breaking changes**

- Since 5.0.0, topology views respect NetBox object-level permissions.
- Saving topology coordinates requires the relevant `add`/`change`
  permissions on the coordinate models: `coordinate`,
  `circuitcoordinate`, `powerpanelcoordinate`, and `powerfeedcoordinate`.

**Migration notes**

- Review the permissions of users and groups that use topology views.
  Users who could previously view or edit topology data may need additional
  object/model permissions.

**Compatibility note**

- The plugin readme documents 5.0.3 for NetBox 4.7.x. Its plugin metadata
  advertises a narrower maximum NetBox version (4.7.3), so compatibility with
  later 4.7 patch releases should be confirmed against the plugin's current
  release information.

### netbox-inventory 2.7.1

**Breaking changes**

- `Asset.contact` has been replaced by NetBox Contact Assignments, which
  support multiple contacts and roles.
- The migration automatically transfers existing asset contacts to a new
  role named `Asset contact (migrated)`.
- The former filters `contact_id` and `contact_group_id` have been replaced
  by `contact`, `contact_group`, and `contact_role`.
- CSV imports using the old `contact` column are no longer compatible.
  Requests using obsolete filters may return unfiltered results rather than
  an error.

**Migration notes**

- Check custom API clients, scripts, GraphQL queries, export templates,
  filters, and CSV import workflows for references to `Asset.contact` or
  the old filter names.
- Review the migrated Contact Assignment role after the database migration.

### netbox-floorplan-plugin 0.10.0

**Breaking changes**

- The Floorplan APIs `?brief=1` response is now a brief representation
  containing `id`, `url`, and `display`, rather than the full object
  including canvas data.

**Migration notes**

- API clients that relied on receiving the full Floorplan object while using
  `brief=1` must stop requesting the brief representation.
- Access to the floorplan canvas editor now requires `change_floorplan`.
  Users with view-only permissions can no longer open the editor.

### netbox-documents 0.8.7

No breaking changes were identified in the 0.8.6–0.8.7 updates. Version 0.8.6
adds NetBox 4.7 compatibility by moving list-view actions to NetBox's
`ObjectAction` API; 0.8.7 contains further document-list and presentation
changes.

### netbox-lifecycle 1.1.11

No breaking changes were identified in this update. NetBox 4.7 compatibility
was introduced in 1.1.10; 1.1.11 updates the compatibility information.

### netbox-qrcode 1.0.0

No breaking changes are listed for this release. The release notes describe
bugfixes and maintenance changes alongside NetBox 4.7 compatibility.

---

## Validation

Validation notes are optional. If an upgrade is tested, document the tested
NetBox and plugin versions, relevant workflows, and the outcome here or under
the corresponding plugin section. Do not treat an untested change as validated.
