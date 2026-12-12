import QtQuick 2.0

ListModel
{
    id: mainMenu
    property string logo: "title/title_tv.png"
    property string title: "Recordings Menu"

    ListElement
    {
        menutext: "Tivo TV"
        loaderSource: "TivoTVChannelViewer.qml"
        waterMark: "watermark/tivo.svg"
        feedSource: "Tivo TV"
    }
}
