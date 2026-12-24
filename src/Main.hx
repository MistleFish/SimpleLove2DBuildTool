package;

import haxe.Resource;
import hx.files.OS;
import cpp.Lib;
import haxe.Json;
import hx.strings.Pattern;
import haxe.zip.Writer;
import hx.files.Path;
import hx.files.Dir;
import sys.io.File;
import sys.FileSystem;
import BuildJson;
import BuildPlatforms;


using StringTools;
class Main{
    static final WorkingDirectory:String = "SIMPLELOVEBUILD/";
    static final TempBuildDirectory:String = WorkingDirectory + "Temp/";
    static final BinDirectory:String = WorkingDirectory + "Bin/";

    static var RunningDirectoryPath:Path;
    static var TempDirectoryPath:Path;
    static var WorkingDirectoryPath:Path;
    static var BuildStuff:BuildJson;

    static var BaseCWD = Sys.getCwd();

    public static function main(){
        RunningDirectoryPath = Path.of("./");
        WorkingDirectoryPath = Path.of("./"+WorkingDirectory);
        TempDirectoryPath = Path.of("./"+TempBuildDirectory);
        var args:Array<String> = Sys.args();
        if(args.length <= 0){
            throw "ERROR! no arguments input! please input a command (TODO: write this.)";
        }

        //grab the command and remove it from the args
        var commandToRun:String = args[0].toLowerCase();
        args.remove(args[0]);

        if(!FileSystem.exists(WorkingDirectory + "BuildFile.json")){
            throw "no BuildFile.json found in the " + WorkingDirectory.replace("/", "") + " folder!";
        }
        BuildStuff = Json.parse(File.getContent(WorkingDirectory+"BuildFile.json"));

        switch(commandToRun.toLowerCase()){
            case "build":
                var PlatformsToBuildFor:Array<BuildPlatforms> = [];
                if(FileSystem.exists(TempBuildDirectory)){
                    Dir.of(TempBuildDirectory).delete(true);
                }
                if(FileSystem.exists(BinDirectory)){
                    Dir.of(BinDirectory).delete(true);
                }
                FileSystem.createDirectory(TempBuildDirectory);
                FileSystem.createDirectory(BinDirectory);
                for(arg in args){
                    if(arg.startsWith("-P")){
                        var plat = PlatformFromEndsWith(arg);
                        //if all plat then break after just adding all but the special ones.
                        if(plat == ALL){
                            PlatformsToBuildFor = Type.allEnums(BuildPlatforms);
                            PlatformsToBuildFor.remove(ALL);
                            PlatformsToBuildFor.remove(INVALID);
                            break;
                        }
                        if(plat != INVALID){
                            PlatformsToBuildFor.push(plat);
                        }
                    }
                }
                for(plat in PlatformsToBuildFor){
                    BuildForPlatform(plat);
                }
                //Sys.setCwd(TempBuildDirectory);
        }

    }

    public static function BeSurePathsDoesntIncludeFolder(paths:Array<String>, folderToNotInclude:String){
        var temppp = folderToNotInclude.split("/");
        temppp.remove("");
        temppp = (temppp.join("/")).split("\\");
        temppp.remove("");
        var notInclude = temppp.join("\\");
        if(paths.contains(notInclude)){
            paths.remove(notInclude);
        }

        return paths;
    }

    public static function BuildForPlatform(platform:BuildPlatforms){
        //cleanup from previous builds.
        Sys.setCwd(BaseCWD);
        //waow
        var platformBuildingOn = PlatformFromEndsWith(Sys.systemName().toLowerCase());

        var PathsToCopy:Array<String> = [];
        PathsToCopy = FileSystem.readDirectory("./");
        PathsToCopy = BeSurePathsDoesntIncludeFolder(PathsToCopy, WorkingDirectory);
        for(path in PathsToCopy){
            trace(path);
            if(FileSystem.isDirectory(path)){
                var pathDir = Dir.of(path);
                pathDir.copyTo(TempBuildDirectory + path);
                //TODO: copy dir.   
            }else{
                File.copy(path, TempBuildDirectory + path);
            }
        }

        TempDirectoryPath.toDir().setCWD();
        var gamedotlove = "Game.love";
        var GameloveFile = "../"+gamedotlove;
        if(FileSystem.exists(GameloveFile)){
            FileSystem.deleteFile(GameloveFile);
        }

        ///TODO: windows doesnt have the zip command. how wack. i will need to figure it out
        //this SHOULD work for macos BTW. theres NO difference but i just havent added macos....
        if(platformBuildingOn == LINUX){
            trace("doing linux build!");
            Sys.command("zip -9 -r " + GameloveFile + " .");
        }

        //reset CWD
        Sys.setCwd(BaseCWD);

        //WorkingDirectoryPath.toDir().setCWD();
        switch(platform){
            case LINUX:
                //delete old linux bin folder
                var linuxBinFolder = BinDirectory + "linux";
                if(FileSystem.exists(linuxBinFolder)){
                    FileSystem.deleteDirectory(linuxBinFolder);
                }

                FileSystem.createDirectory(linuxBinFolder);
                var love2dRunExecutable = linuxBinFolder + "/LinuxLove2DRun";
                File.saveBytes(love2dRunExecutable, Resource.getBytes("LinuxLove2DRunTool/bin/cpp/Main"));

                var loveExecutable = linuxBinFolder + "/love";
                File.copy(WorkingDirectory+BuildStuff.LinuxLoveAppimage, loveExecutable);
                File.copy(WorkingDirectory+gamedotlove, linuxBinFolder + "/Game.love");


            case WINDOWS:
                //delete any possible existing win bin folder then remake it.
                var windowsBinFolder = BinDirectory + "windows";
                if(FileSystem.exists(windowsBinFolder)){
                    FileSystem.deleteDirectory(windowsBinFolder);
                }
                //do NOT create windowsbinfolder? since .copyto makes it and doesnt like it being there??
                //Dir.of(windowsBinFolder).create();

                //copy over windows distribution requirements.
                var windowsDistReqs:Dir = Dir.of(WorkingDirectory + BuildStuff.WindowsLoveFiles);
                windowsDistReqs.copyTo(windowsBinFolder);

                //TODO: what do do on windows? think mark. think.
                if(platformBuildingOn == LINUX){

                    var endingCommand:String = "cat [lovedotexe] [gamedotlove] > [gamedotexe]";

                    //replace the love.exe part... (this is the distributed love.exe from the love website!)
                    endingCommand = endingCommand.replace("[lovedotexe]", windowsBinFolder+"/love.exe");
                    //replace the Game.love part.... (this is your game itself. the one compiled earlier)
                    endingCommand = endingCommand.replace("[gamedotlove]", WorkingDirectory+gamedotlove);
                    //finally, replace the gamedotexe part. this is the outted game exe!
                    endingCommand = endingCommand.replace("[gamedotexe]",  windowsBinFolder+"/Game.exe");
                    Sys.command(endingCommand);
                    trace(endingCommand);

                }
                //now love.exe is not required.
                if(FileSystem.exists(windowsBinFolder + "/love.exe")){
                    FileSystem.deleteFile(windowsBinFolder + "/love.exe");
                }
                //delete unrequired lovec file to stop possible issues.....
                var possibleLoveCFile:String = windowsBinFolder + "/lovec.exe";
                if(FileSystem.exists(possibleLoveCFile)){
                    FileSystem.deleteFile(possibleLoveCFile);
                }
                //cat /usr/bin/love SuperGame.love > SuperGame
            case _:
        }
    }

    public static function PlatformFromEndsWith(thing:String):BuildPlatforms{
        if(thing.endsWith("linux")){
            return LINUX;
        }
        if(thing.endsWith("windows")){
            return WINDOWS;
        }
        return INVALID;
    }
}


/**
// recursive read a directory, add the file entries to the list
function getEntries(dir:String, entries:List<haxe.zip.Entry> = null, inDir:Null<String> = null) {
    if (entries == null) entries = new List<haxe.zip.Entry>();
    if (inDir == null) inDir = dir;
    for(file in sys.FileSystem.readDirectory(dir)) {
        var path = haxe.io.Path.join([dir, file]);
        if (sys.FileSystem.isDirectory(path)) {
            getEntries(path, entries, inDir);
        } else {
            var bytes:haxe.io.Bytes = haxe.io.Bytes.ofData(sys.io.File.getBytes(path).getData());
            var entry:haxe.zip.Entry = {
                fileName: StringTools.replace(path, inDir, ""), 
                fileSize: bytes.length,
                fileTime: Date.now(),
                compressed: false,
                dataSize: sys.FileSystem.stat(path).size,
                data: bytes,
                crc32: haxe.crypto.Crc32.make(bytes)
            };
            entries.push(entry);
        }
    }
    return entries;
}
// create the output file 
var out = sys.io.File.write("output.zip", true);
// write the zip file
var zip = new haxe.zip.Writer(out);
zip.write(getEntries("build/game/"));
**/