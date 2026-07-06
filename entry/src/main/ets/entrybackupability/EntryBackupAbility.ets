import { hilog } from '@kit.PerformanceAnalysisKit';
import { BackupExtensionAbility, BundleVersion } from '@kit.CoreFileKit';
import { lifecycleText, setLifecycleResourceManager } from '../common/LifecycleResources';

const DOMAIN = 0x0000;

export default class EntryBackupAbility extends BackupExtensionAbility {
  async onBackup() {
    setLifecycleResourceManager(this.context.resourceManager);
    hilog.info(DOMAIN, lifecycleText('hilog_tag_backup'), lifecycleText('log_backup_ok'));
    await Promise.resolve();
  }

  async onRestore(bundleVersion: BundleVersion) {
    setLifecycleResourceManager(this.context.resourceManager);
    hilog.info(
      DOMAIN,
      lifecycleText('hilog_tag_backup'),
      lifecycleText('log_restore_ok'),
      JSON.stringify(bundleVersion)
    );
    await Promise.resolve();
  }
}
