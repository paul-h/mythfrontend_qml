import QtQuick
import QtQml.XmlListModel
import QtQuick.Controls

import Base 1.0
import Models 1.0
import Dialogs 1.0
import SqlQueryModel 1.0
import mythqml.net 1.0

BaseScreen
{
    id: root

    defaultFocusItem: feedList
    property string currentFeed: ""

    property bool loading: articleModel.status == XmlListModel.Loading

    Component.onCompleted:
    {
        showTitle(true, "RSS Feeds");
        setHelp("https://mythqml.net/help/rss_feeds.php#top");
        showTime(true);
        showTicker(false);
    }

    Keys.onPressed: event =>
    {
        event.accepted = true;

        if (event.key === Qt.Key_F1)
        {
            searchDialog.model = rssFeedsModel.categoryModel
            searchDialog.showSelected(rssFeedsModel.category);
        }
        else if (event.key === Qt.Key_F2 || event.key === Qt.Key_I)
        {
            infoDialog.infoText = '<font  color="yellow"><b>Title: </font><br>' + mythUtils.replaceHtmlChar(articleModel.get(articleList.currentIndex).title) + '<br><br>' +
                    '<font  color="yellow"><b>Description: </font><br>' + mythUtils.replaceHtmlChar(articleModel.get(articleList.currentIndex).description.replace(/\n/g, "<br>")) + '<br><br>' +
                    '<font  color="yellow"><b>Published Date: </font><br>' + mythUtils.replaceHtmlChar(articleModel.get(articleList.currentIndex).pubDate) + '<br><br>' +
                    '<font  color="yellow"><b>Link: </font><br>' + mythUtils.replaceHtmlChar(articleModel.get(articleList.currentIndex).link.replace(/\n/g, "<br>"));
            infoDialog.show(feedList);
        }
        else if (event.key === Qt.Key_F3)
        {
        }
        else if (event.key === Qt.Key_F4)
        {
            var item = stack.push({item: Qt.resolvedUrl("settings/RssFeedsEditor.qml"), properties:{feedid: rssFeedsModel.get(feedList.currentIndex, "feedid")}});
            item.saved.connect(reloadFeeds);
        }
        else if (event.key === Qt.Key_F5)
        {
        }
        else
            event.accepted = false;
    }

    BaseBackground
    {
        x: xscale(20); y: yscale(50); width: parent.width - xscale(40); height: yscale(440)
    }

    Component
    {
        id: listRow

        Item
        {
            width: feedList.width; height: yscale(50)
            z: 99

            property bool selected: ListView.isCurrentItem
            property bool focused: feedList.focus

            Image
            {
               id: feedIcon
               x: xscale(3); y: yscale(3); height: parent.height - yscale(6); width: height
               source: if (icon) icon; else mythUtils.findThemeFile("images/grid_noimage.png")
            }

            ListText
            {
                x: feedIcon.width + xscale(6)
                width: feedList.width; height: yscale(50)
                text: name
            }
        }
    }

    ButtonList
    {
        id: feedList
        x: xscale(30); y: yscale(60); width: parent.width / 2 - xscale(40); height: yscale((8 * 50) + (7 * 3))
        spacing: 3
        clip: true
        model: rssFeedsModel.model
        delegate: listRow

        onCurrentIndexChanged:
        {
            root.currentFeed = rssFeedsModel.get(currentIndex, "url");
            articleList.currentIndex = 0
            articleModel.reload();
        }

        Component.onCompleted:
        {
            root.currentFeed = rssFeedsModel.get(currentIndex, "url");
            articleList.currentIndex = 0
            articleModel.reload()
        }

        KeyNavigation.left: previousFocusItem ? previousFocusItem : articleList;
        KeyNavigation.right: articleList;
    }

    RssFeedsModel
    {
        id: rssFeedsModel
    }

    RssArticleModel
    {
        id: articleModel
        source: root.currentFeed
        onLoaded: updateArticleDetails()
    }

    Component
    {
        id: articleDelegate

        Item
        {
            width: articleList.width
            height: yscale(103)

            property bool selected: ListView.isCurrentItem
            property bool focused: articleList.focus
            property real itemSize: articleList.itemWidth
            property string iconUrl: ""

            Image
            {
                id: icon
                x: xscale(10); y: yscale(10); width: parent.height - xscale(20); height: parent.height - yscale(20)
                source: parent.iconUrl
            }

            ListText
            {
                id: titleText

                x: icon.width + xscale(20); y: yscale(10)
                width: parent.width - icon.width - xscale(30)
                height: parent.height - yscale(20)
                text: mythUtils.replaceHtmlChar(title)
                multiline: true
            }

            BusyIndicator
            {
                scale: 0.8
                running: true //root.loading
                visible: root.loading  //articleDelegate.ListView.isCurrentItem && root.loading
                anchors.centerIn: parent
            }

            Component.onCompleted: iconUrl = findArticleImage(index);
        }
    }

    ButtonList
    {
        id: articleList
        property int itemWidth: 190

        x: parent.width / 2 + xscale(10); y: yscale(60); width: parent.width / 2- xscale(40); height: yscale(421)
        model: articleModel
        clip: true
        delegate: articleDelegate
        spacing: 3

        KeyNavigation.left: feedList;
        KeyNavigation.right: feedList;

        Keys.onReturnPressed:
        {
            defaultFocusItem = articleList;
            if (isPanel)
                panelStack.push(Qt.resolvedUrl("WebBrowser.qml"), {url: articleModel.get(articleList.currentIndex).link, zoomFactor: xscale(1.0)});
            else
                stack.push(Qt.resolvedUrl("WebBrowser.qml"), {url: articleModel.get(articleList.currentIndex).link, zoomFactor: xscale(1.0)});
        }

        onCurrentIndexChanged:
        {
            updateArticleDetails();
        }
    }

    BaseBackground
    {
        x: xscale(20); y: yscale(495); width: parent.width - xscale(40); height: yscale(180)
    }

    Image
    {
        id: articleImage
        x: xscale(30); y: yscale(505); width: xscale(160); height: yscale(160)
        onStatusChanged:  if (status == Image.Error) source = mythUtils.findThemeFile("images/grid_noimage.png")
    }

    TitleText
    {
        id: titleText
        x: xscale(230); y: yscale(505); width: parent.width - x - xscale(30); height: yscale(70)
        verticalAlignment: Text.AlignTop
        multiline: true
    }

    InfoText
    {
        id: descText
        x: xscale(230); y: yscale(575); width: parent.width - x - xscale(30); height: yscale(95)
        verticalAlignment: Text.AlignTop
        multiline: true
    }

    Footer
    {
        id: footer
        redText: "Show (All)"
        greenText: "Info"
        yellowText: ""
        blueText: "Edit Feeds"
    }

    InfoDialog
    {
        id: infoDialog
        width: xscale(800)
    }

    SearchListDialog
    {
        id: searchDialog

        title: "Choose a category"
        message: ""

        onAccepted:
        {
            feedList.focus = true;

        }
        onCancelled:
        {
            feedList.focus = true;
        }

        onItemSelected:
        {
            if (itemText != "<All Categories>")
            {
                rssFeedsModel.category = itemText;
                feedList.currentIndex = 0;
                root.currentFeed = rssFeedsModel.get(feedList.currentIndex, "url");
                articleList.currentIndex = 0
                articleModel.reload();

                footer.redText = "Show (" + itemText + ")"
            }
            else
            {
                rssFeedsModel.category = "";
                feedList.currentIndex = 0;
                root.currentFeed = rssFeedsModel.get(feedList.currentIndex, "url");
                articleList.currentIndex = 0
                articleModel.reload();
                footer.redText = "Show (All)"
            }

            feedList.focus = true;

            //updateArticleDatails();
        }
    }

    function findArticleImage(index)
    {
        if (!articleModel.get(index))
            return mythUtils.findThemeFile("images/grid_noimage.png");

        if (articleModel.get(index).image !== "")
            return articleModel.get(index).image;
        //else if (articleModel.get(index).mediaContentUrl !== "")
        //    return articleModel.get(index).mediaContentUrl;
        //else if (articleModel.get(index).mediaContentUrl2 !== "")
        //    return articleModel.get(index).mediaContentUrl2;
        else if (articleModel.get(index).enclosureType === "image" && articleModel.get(index).enclosureUrl !== "")
            return articleModel.get(index).enclosureUrl;
        else if (rssFeedsModel.data(rssFeedsModel.index(feedList.currentIndex, 2)) !== "")
            return rssFeedsModel.data(rssFeedsModel.index(feedList.currentIndex, 2))
        else
            return mythUtils.findThemeFile("images/grid_noimage.png");
    }

    function updateArticleDetails()
    {
        if (articleList.currentIndex === -1)
            return;

        titleText.text = articleModel.get(articleList.currentIndex) ? mythUtils.replaceHtmlChar(articleModel.get(articleList.currentIndex).title) : "";

        // description
        descText.text = articleModel.get(articleList.currentIndex) ? mythUtils.replaceHtmlChar(articleModel.get(articleList.currentIndex).description) : "";

        // icon
        articleImage.source = findArticleImage(articleList.currentIndex)
    }

    function reloadFeeds()
    {
        root.currentFeed = rssFeedsModel.get(currentIndex, "url");
        articleList.currentIndex = 0
        articleModel.reload()
    }
}
