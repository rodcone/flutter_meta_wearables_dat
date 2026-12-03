package io.rodcone.flutter_meta_wearables_dat

import android.os.Bundle
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import org.junit.jupiter.api.Test
import org.mockito.Mockito.mock
import org.mockito.Mockito.`when`

class DatPrivacyConfigurationTest {
    @Test fun `only an unpreserved crash opt out blocks initialization`() {
        assertNull(datPrivacyMigrationMessage(null))
        for (oldOptOut in listOf(false, true)) {
            for (combinedOptOut in listOf(false, true)) {
                val metadata = mock(Bundle::class.java)
                `when`(metadata.getBoolean("com.meta.wearable.mwdat.CRASH_REPORTING_OPT_OUT", false))
                    .thenReturn(oldOptOut)
                `when`(metadata.getBoolean("com.meta.wearable.mwdat.ANALYTICS_OPT_OUT", false))
                    .thenReturn(combinedOptOut)
                val message = datPrivacyMigrationMessage(metadata)
                if (oldOptOut && !combinedOptOut) assertNotNull(message) else assertNull(message)
            }
        }
    }
}
