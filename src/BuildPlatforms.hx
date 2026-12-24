package;

enum BuildPlatforms{
    WINDOWS;
    LINUX;

    //simply for the function of translating string->thing
    INVALID;
    //"ALL" means every platform in one. like it'll export them all seperately but as one command. simpler
    ALL;
    //.love file
    LOVEFILE;
}