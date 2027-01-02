<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockItems.aspx.cs" Inherits="inventory_department.ItemModule___alysa.StockItems" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-3">
        <div>
            <h1>Stock Items</h1>
            <span class="text-secondary">Module 1 by Alysa</span>
        </div>
        <a class="btn btn-stok" href="StockItemForm.aspx">Add item</a>
    </div>

    <%-- Search and filters --%>
    <asp:Panel ID="pnlFilter" runat="server" CssClass="row g-3 align-items-end mb-3" DefaultButton="btnApply">
        <div class="col-md-5">
            <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="form-label">Search</asp:Label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Item code or name" />
        </div>
        <div class="col-md-3">
            <asp:Label runat="server" AssociatedControlID="ddlCategory" CssClass="form-label">Category</asp:Label>
            <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="All categories" />
                <asp:ListItem>Furniture</asp:ListItem>
                <asp:ListItem>Stationery</asp:ListItem>
                <asp:ListItem>Catering</asp:ListItem>
                <asp:ListItem>Equipment</asp:ListItem>
                <asp:ListItem>Sports</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-3">
            <asp:Label runat="server" AssociatedControlID="ddlStatus" CssClass="form-label">Status</asp:Label>
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="All statuses" />
                <asp:ListItem>In stock</asp:ListItem>
                <asp:ListItem>Low</asp:ListItem>
                <asp:ListItem>Out of stock</asp:ListItem>
                <asp:ListItem>Inactive</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-1">
            <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="btn btn-plain w-100" OnClick="btnApply_Click" />
        </div>
    </asp:Panel>

    <%-- List of items. Click a column heading to sort. --%>
    <div class="card table-responsive">
        <asp:GridView ID="gvItems" runat="server" CssClass="table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="ItemID"
            AllowSorting="True" OnSorting="gvItems_Sorting" AllowPaging="True" PageSize="10" OnPageIndexChanging="gvItems_PageIndexChanging"
            ShowFooter="True" EmptyDataText="No items found." OnRowDeleting="gvItems_RowDeleting">
            <footerstyle cssclass="foot" />
            <pagerstyle cssclass="pager" />
            <columns>
                <asp:BoundField DataField="ItemCode" HeaderText="Code" SortExpression="ItemCode" />
                <asp:BoundField DataField="ItemName" HeaderText="Item" SortExpression="ItemName" />
                <asp:BoundField DataField="Category" HeaderText="Category" SortExpression="Category" />
                <asp:BoundField DataField="UnitCost" HeaderText="Unit cost (RM)" SortExpression="UnitCost" DataFormatString="{0:N2}" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="Balance" HeaderText="Balance" SortExpression="Balance" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="ReorderLevel" HeaderText="Reorder at" SortExpression="ReorderLevel" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="StockValue" HeaderText="Value (RM)" SortExpression="StockValue" DataFormatString="{0:N2}" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:TemplateField HeaderText="Status" SortExpression="StockStatus">
                    <itemtemplate><span class='<%# inventory_department.Db.BadgeClass(Eval("StockStatus").ToString()) %>'><%#: Eval("StockStatus") %></span></itemtemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Actions">
                    <itemtemplate>
                        <a class="link-edit" href='StockItemForm.aspx?id=<%# Eval("ItemID") %>'>Edit</a>
                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CssClass="link-delete" CausesValidation="false"
                            OnClientClick='<%# ConfirmText((int)Eval("RecordCount")) %>'>
                            Delete</asp:LinkButton>
                    </itemtemplate>
                </asp:TemplateField>
            </columns>
        </asp:GridView>
    </div>
</asp:Content>
