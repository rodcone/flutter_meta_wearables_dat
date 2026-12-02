package io.rodcone.flutter_meta_wearables_dat_mock_device

import android.content.Context
import android.content.pm.PackageManager
import android.os.Bundle

internal const val DAT_PRIVACY_MIGRATION_REQUIRED = "DAT_PRIVACY_MIGRATION_REQUIRED"
private const val LEGACY_OPT_OUT = "com.meta.wearable.mwdat.CRASH_REPORTING_OPT_OUT"
private const val COMBINED_OPT_OUT = "com.meta.wearable.mwdat.ANALYTICS_OPT_OUT"

// Core and mock are independently packaged and either can be the first to call DAT.
internal fun datPrivacyConfigurationError(context: Context): String? {
    val metadata = try {
        context.packageManager.getApplicationInfo(context.packageName, PackageManager.GET_META_DATA).metaData
    } catch (error: PackageManager.NameNotFoundException) {
        return "Cannot verify DAT privacy settings for this application."
    }
    return datPrivacyMigrationMessage(metadata)
}

internal fun datPrivacyMigrationMessage(metadata: Bundle?): String? {
    // Match DAT's own Bundle.getBoolean reads, including its false default.
    if (metadata?.getBoolean(LEGACY_OPT_OUT, false) == true &&
            !metadata.getBoolean(COMBINED_OPT_OUT, false)) {
        return "Set $COMBINED_OPT_OUT to true in AndroidManifest.xml to preserve " +
                "the crash-reporting opt-out before initializing Meta Wearables DAT."
    }
    return null
}
