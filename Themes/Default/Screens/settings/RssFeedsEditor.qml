import QtQuick 2.0
import Base 1.0
import Models 1.0
import SqlQueryModel 1.0

BaseScreen
{
    defaultFocusItem: feedList

    property int feedid: undefined

    Component.onCompleted:
    {
        showTitle(true, "RSS Feeds Editor");
        setHelp("https://mythqml.net/help/settings_rssfeeds_editor.php#top");
        showTime(true);
        showTicker(false);
    }

    Keys.onPressed:
    {
        event.accepted = true;

        if (event.key === Qt.Key_F1)
        {
            var date_modified;
            var podcast;

            // RED - add
            date_modified = Qt.formatDateTime(new Date(Date.now()), "yyyy-MM-ddThh:mm:ss");;
            podcast = false;
            dbUtils.addRSSFeed(nameEdit.text, categoryEdit.text, urlEdit.text, iconEdit.text, date_modified, podcast)
            rssFeedsModel.reload();
        }
        else if (event.key === Qt.Key_F2)
        {
            // GREEN - update
            date_modified = Qt.formatDateTime(new Date(Date.now()), "yyyy-MM-ddThh:mm:ss");;
            podcast = false;
            dbUtils.updateRSSFeed(rssFeedsModel.get(feedList.currentIndex, "feedid"), nameEdit.text, categoryEdit.text, urlEdit.text, iconEdit.text, date_modified, podcast);
            rssFeedsModel.reload();
        }
        else if (event.key === Qt.Key_F3)
        {
            // YELLOW - delete
            dbUtils.deleteRSSFeed(rssFeedsModel.get(feedList.currentIndex, "feedid"));
            rssFeedsModel.reload();
        }
        else if (event.key === Qt.Key_F4)
        {
            // BLUE - copy
        }
        else if (event.key === Qt.Key_H)
        {
            window.showHelp();
        }
        else
            event.accepted = false;
    }

    SqlQueryModel
    {
        id: rssFeedsModel

        sql: "SELECT feedid, name, category, url, icon, date_modified, podcast FROM rssfeeds ORDER BY name";

        database: "mythqml"

        onSqlChanged:
        {
            while (canFetchMore(index(-1, -1)))
                fetchMore(index(-1, -1));
        }
    }

    LabelText
    {
        x: xscale(20); y: yscale(50)
        text: "RSS Feeds:"
    }

    Component
    {
        id: listRow
        ListItem
        {
            ListText
            {
                x: xscale(5); y: 0
                width: feedList.width - xscale(10)
                text: name
            }
        }
    }

    Item
    {
        id: topGroup
        x: xscale(20); y: yscale(100); width: xscale(400); height: yscale(540)
        BaseBackground { anchors.fill: parent }
        ButtonList
        {
            id: feedList;
            spacing: 3
            anchors.fill: parent;
            anchors.margins: xscale(10)
            model: rssFeedsModel
            delegate: listRow
            KeyNavigation.left: nameEdit
            KeyNavigation.right: nameEdit
            onCurrentIndexChanged:
            {
                nameEdit.text = rssFeedsModel.get(currentIndex, "name");
                categoryEdit.text = rssFeedsModel.get(currentIndex, "category");
                urlEdit.text = rssFeedsModel.get(currentIndex, "url");
                iconEdit.text = rssFeedsModel.get(currentIndex, "icon");
            }
        }
    }

    LabelText
    {
        x: xscale(460); y: yscale(50)
        text: "Name:"
    }

    BaseEdit
    {
        id: nameEdit
        x: xscale(460); y: yscale(100)
        width: xscale(500)
        height: yscale(50)
        KeyNavigation.up: saveButton
        KeyNavigation.down: categoryEdit
        KeyNavigation.left: feedList
        KeyNavigation.right: feedList
    }

    LabelText
    {
        x: xscale(460); y: yscale(150)
        text: "Category:"
    }

    BaseEdit
    {
        id: categoryEdit
        x: xscale(460); y: yscale(200)
        width: xscale(500)
        height: yscale(50)
        KeyNavigation.up: nameEdit
        KeyNavigation.down: urlEdit
        KeyNavigation.left: feedList
        KeyNavigation.right: feedList
    }

    LabelText
    {
        x: xscale(460); y: yscale(250)
        text: "url:"
    }

    BaseEdit
    {
        id: urlEdit
        x: xscale(460); y: yscale(300)
        width: xscale(800)
        height: yscale(50)
        KeyNavigation.up: categoryEdit
        KeyNavigation.down: iconEdit
        KeyNavigation.left: feedList
        KeyNavigation.right: feedList
    }

    LabelText
    {
        x: xscale(460); y: yscale(350)
        text: "icon:"
    }

    BaseEdit
    {
        id: iconEdit
        x: xscale(460); y: yscale(400)
        width: xscale(800)
        height: yscale(50)
        KeyNavigation.up: urlEdit
        KeyNavigation.down: saveButton
        KeyNavigation.left: feedList
        KeyNavigation.right: feedList
    }

    BaseButton
    {
        id: saveButton;
        x: parent.width - width - xscale(50); y: yscale(615);
        text: "Save";
        KeyNavigation.up: iconEdit
        KeyNavigation.down: nameEdit
        onClicked: save()
    }

    Footer
    {
        id: footer
        redText: "Add"
        greenText: "Update"
        yellowText: "Delete"
        blueText: "Copy"
    }

    function save()
    {
        var date_modified = Qt.formatDateTime(new Date(Date.now()), "yyyy-MM-ddThh:mm:ss");;
        var podcast = false;
        dbUtils.updateRSSFeed(rssFeedsModel.get(feedList.currentIndex, "feedid"), nameEdit.text, categoryEdit.text, urlEdit.text, iconEdit.text, date_modified, podcast);
        rssFeedsModel.reload();

        returnSound.play();
        stack.pop();
    }
}
