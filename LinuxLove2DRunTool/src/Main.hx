package;

import sys.io.Process;

class Main{
    public static function main(){
        var myArgs = Sys.args();
        Sys.command("./love", ["Game.love"].concat(myArgs));
        //var theGame = new Process("./love", ["Game.love"].concat(myArgs), true);
    }
}