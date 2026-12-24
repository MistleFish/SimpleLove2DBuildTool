# Simple Love2D BuildTool  
im just annoyed theres so many options yet none of them are simple to install and use...  
so im making one thats supposed to be a single file install with a simple buildfile.  

# Install!  
simply put the release into your system path and it should work.  
TODO: no release for now... im lazy and this is a personal project... maybe work on it more once game is release....   

# Linux Support?  
i use linux. but seeing the ways suggested to package a love2d game for linux i hate it!  
so theres an included LinuxLove2DRunTool project specifically for building for linux.  
feel ENTIRELY free to throw me a PR to add regular linux support. for now this is more a personal project  

# Usage on Windows?  
i dont have a windows system to test on.  
(i know, blasphemy.... but!! you COULD add it if you wish!)  

# Setup:  
1) create a folder named `SIMPLELOVEBUILD` at the root of your love2d project  
2) create a file named `BuildFile.json` inside the abovementioned folder  
3) use the below json as a template  
```json
{
    "WindowsLoveFiles": "dist/windows",
    "LinuxLoveAppimage": "dist/linux/love"
}
```
these directories are local to the `SIMPLELOVEBUILD` folder  
4) (building to windows) go to https://love2d.org/ and download "64-bit zipped" and unzip it in the directory listed for "WindowsLoveFiles"  
(E.G: for the example above: it'd go under SIMPLELOVEBUILD/dist/windows/love.exe (and the other files around it))  
4) (building to linux) go to https://love2d.org/ and download "AppImage x86_64" and copy it to the path listed under "LinuxLoveAppImage"  
(THE PATH INCLUDES THE EXECUTABLE NAME!!! in this case its named "love")  

# Use:  
//TODO: maybe a better name for the executable...  
slbt build  

# Build:  
setup haxe (see the haxe website.)  
install https://lib.haxe.org/p/haxe-files/4.0.1/  
run `haxe build.hxml`  

# Legal mumbo jumbo:  
inlcuded license pertains to everything in this github repo, anything packaged using this program does not require anything to do with this project (but it is asked you pretty please mention me 🥺)  
any included libraries's licenses are seperately outlined on their own findplaces (mainly haxelib)  


# TODO:  
make this tool work on windows  

make linux packaging follow the regular love2d linux packaging guide  
(its just so weird...)  

otherwise, find a less like really freakin weird way to build the linux run tool?  
like when i build SLBT it autobuilds LLRT  

maybe rename from SimpleLove2DBuildTool to SimpleLove2DPackageTool? shrugs. lazy.  