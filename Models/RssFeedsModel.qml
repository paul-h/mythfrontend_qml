import QtQuick 2.0

import mythqml.net 1.0
import SortFilterProxyModel 0.2
import SqlQueryModel 1.0

Item
{
    id: root

    property alias model: rssFeedsModel
    property alias count: rssFeedsModel.count
    property var categoryModel: ListModel{}

    // query properties
    property string category: "<All Categories>"
    property string sortField: "name"
    property bool   sortReversed: false

    signal loaded();

    onCategoryChanged: updateSQL();
    onSortFieldChanged: updateSQL();
    onSortReversedChanged: updateSQL();

    Component.onCompleted:
    {
        categoriesModel.sql = "SELECT DISTINCT category FROM rssfeeds ORDER BY category";
        updateSQL();
    }

    SqlQueryModel
    {
        id: categoriesModel
        database: "mythqml"

        onSqlChanged:
        {
            while (canFetchMore(index(-1, -1)))
                fetchMore(index(-1, -1));

            loadCategories();
        }
    }

    SqlQueryModel
    {
        id: rssFeedsModel
        database: "mythqml"
        sql: "SELECT feedid, name, category, url, icon, date_modified, podcast FROM rssfeeds ";

        onSqlChanged:
        {
            while (canFetchMore(index(-1, -1)))
                fetchMore(index(-1, -1));

            root.loaded();
        }
    }

    function updateSQL()
    {
        var newSQL = "SELECT feedid, name, category, url, icon, date_modified, podcast FROM rssfeeds";
        var whereAdded = false;

        if (category !== "" && category != "<All Categories>")
            newSQL = newSQL + " WHERE category = '" + category + "'";

        newSQL = newSQL + " ORDER BY " + sortField + (sortReversed ? " DESC" : " ASC");

        rssFeedsModel.sql =  newSQL;
    }

    function loadCategories()
    {
        var x;
        var categories = [];

        root.categoryModel.clear();

        for (x = 0; x < categoriesModel.rowCount(); x++)
        {
            var category = categoriesModel.data(categoriesModel.index(x, 0));

            if (categories.indexOf(category) < 0)
                categories.push(category);
        }

        categories.sort();

        root.categoryModel.append({"item": "<All Categories>"});

        for (x = 0; x < categories.length; x++)
        {
            root.categoryModel.append({"item": categories[x]});
        }
    }

    function expandNode(tree, path, node)
    {

    }

    function get(index, field)
    {
        return model.get(index, field);
    }

    function getIndexFromId(feedId)
    {
        for (var x = 0; x < listModel.count; x++)
        {
            var item = listModel.get(x);

            if (item.feedid == feedId)
                return x;
        }

        return -1;
    }
}
