import flixel.FlxG;
import openfl.utils.Assets;
import openfl.media.Sound;

// TESTMODE
var forzarInstAlt:Bool = false; 

var probabilidadAlt:Float = 15;

public var esInstAlt:Bool = false;

function create() {
    if (forzarInstAlt || FlxG.random.bool(probabilidadAlt)) {
        var songName:String = PlayState.SONG.meta.name;
        
        var altPath:String = "assets/songs/" + songName + "/song/Inst-alt.ogg";
        
        var altPath2:String = "assets/songs/" + songName + "/Inst-alt.ogg";

        var rutaFinal:String = null;
        if (Assets.exists(altPath)) {
            rutaFinal = altPath;
        } else if (Assets.exists(altPath2)) {
            rutaFinal = altPath2;
        }

        if (rutaFinal != null) {
            esInstAlt = true;
            var nuevaInst:Sound = Assets.getSound(rutaFinal);
            FlxG.sound.music.loadEmbedded(nuevaInst);
            trace("MODO SHARK DJ ACTIVO" + (forzarInstAlt ? " [MODO TEST]" : ""));
        } else {
            trace("MODO SHARK DJ NO FUNCA (no sé encontró la ruta del archivo): " + altPath + " ni en " + altPath2);
        }
    }
}