package uz.yangialifbo.keyboard;

import android.annotation.TargetApi;
import android.content.Context;
import android.content.SharedPreferences;
import android.service.quicksettings.Tile;
import android.service.quicksettings.TileService;

/**
 * Bildirishnomalar pardasidagi tezkor tugma: «Yangi alifbo» ni bir bosishda
 * yoqish/o'chirish (masalan, inglizcha yozganda). Android 7.0+.
 */
@TargetApi(24)
public class ToggleTile extends TileService {

    private SharedPreferences prefs() {
        return getSharedPreferences(AutoService.PREFS, Context.MODE_PRIVATE);
    }

    @Override
    public void onStartListening() {
        update();
    }

    @Override
    public void onClick() {
        SharedPreferences p = prefs();
        p.edit().putBoolean(AutoService.KEY_ON, !p.getBoolean(AutoService.KEY_ON, true)).apply();
        update();
    }

    private void update() {
        Tile t = getQsTile();
        if (t == null) return;
        boolean on = prefs().getBoolean(AutoService.KEY_ON, true);
        t.setState(on ? Tile.STATE_ACTIVE : Tile.STATE_INACTIVE);
        t.setLabel("Yangi alifbo");
        t.updateTile();
    }
}
