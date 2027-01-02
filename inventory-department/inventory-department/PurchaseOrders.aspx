<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PurchaseOrders.aspx.cs" Inherits="inventory_department.OrderModule___tima.PurchaseOrders" %>
 
 
<%-- Page content. sebab nak panggil kat Site.Master --%>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <%-- Page title and the button that opens a blank order form. --%>
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-3">
        <div>
            <h1>Purchase Orders</h1>
            <span class="text-secondary">Module 4 by Tima</span>
        </div>
        <a class="btn btn-stok" href="PurchaseOrderForm.aspx">New order</a>
    </div>
 
    <%-- Search and filters --%>
    <asp:Panel ID="pnlFilter" runat="server" CssClass="row g-3 align-items-end mb-3" DefaultButton="btnApply">
        <%-- Search box: the user can type an order, supplier or item. --%>
        <div class="col-md-7">
            <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="form-label">Search</asp:Label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Order, supplier or item" />
        </div>
        <%-- Status filter: the empty value means show all statuses. --%>
        <div class="col-md-4">
            <asp:Label runat="server" AssociatedControlID="ddlStatus" CssClass="form-label">Status</asp:Label>
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="All statuses" />
                <asp:ListItem>Draft</asp:ListItem>
                <asp:ListItem>Ordered</asp:ListItem>
                <asp:ListItem>Part received</asp:ListItem>
                <asp:ListItem>Completed</asp:ListItem>
                <asp:ListItem>Cancelled</asp:ListItem>
            </asp:DropDownList>
        </div>
        <%-- Apply button: runs btnApply_Click. Pressing Enter in this panel also clicks it. --%>
        <div class="col-md-1">
            <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="btn btn-plain w-100" OnClick="btnApply_Click" />
        </div>
    </asp:Panel>
 
    <%-- List of orders. Click a column heading to sort. --%>
    <div class="card table-responsive">
        <%-- GridView settings: 10 orders per page, sorting, a footer row, and a message when the list is empty. --%>
        <asp:GridView ID="gvOrders" runat="server" CssClass="table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="OrderID"
            AllowSorting="True" OnSorting="gvOrders_Sorting" AllowPaging="True" PageSize="10" OnPageIndexChanging="gvOrders_PageIndexChanging"
            ShowFooter="True" EmptyDataText="No orders found." OnRowDeleting="gvOrders_RowDeleting">
            <footerstyle cssclass="foot" />
            <pagerstyle cssclass="pager" />
            <columns>
                <%-- Order details. SortExpression is the column used when the heading is clicked. --%>
                <asp:BoundField DataField="OrderNo" HeaderText="Order" SortExpression="OrderNo" />
                <asp:BoundField DataField="ItemName" HeaderText="Item" SortExpression="ItemName" />
                <asp:BoundField DataField="SupplierName" HeaderText="Supplier" SortExpression="SupplierName" />
                <asp:BoundField DataField="OrderDate" HeaderText="Ordered on" SortExpression="OrderDate" DataFormatString="{0:d MMM yyyy}" />
                <%-- Number columns are right aligned with the num class. N2 shows two decimal places. --%>
                <asp:BoundField DataField="Quantity" HeaderText="Quantity" SortExpression="Quantity" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="Total" HeaderText="Total (RM)" SortExpression="Total" DataFormatString="{0:N2}" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:BoundField DataField="ReceivedRate" HeaderText="Received" SortExpression="ReceivedRate" DataFormatString="{0:0.0}%" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <%-- Status label. Db.BadgeClass chooses the CSS class for each status. --%>
                <asp:TemplateField HeaderText="Status" SortExpression="Status">
                    <itemtemplate><span class='<%# inventory_department.Db.BadgeClass(Eval("Status").ToString()) %>'><%#: Eval("Status") %></span></itemtemplate>
                </asp:TemplateField>
                <%-- Actions for each order. --%>
                <asp:TemplateField HeaderText="Actions">
                    <itemtemplate>
                        <%-- Opens the form with the order ID. Completed orders show View, others show Edit. --%>
                        <a class="link-edit" href='PurchaseOrderForm.aspx?id=<%# Eval("OrderID") %>'><%# Eval("Status").ToString() == "Completed" ? "View" : "Edit" %></a>
                        <%-- Delete is shown for draft orders only, and asks the user to confirm first. --%>
                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CssClass="link-delete" CausesValidation="false"
                            Visible='<%# Eval("Status").ToString() == "Draft" %>'
                            OnClientClick="return confirm('Delete this draft order for good?');">
                            Delete</asp:LinkButton>
                    </itemtemplate>
                </asp:TemplateField>
            </columns>
        </asp:GridView>
    </div>
    <%-- Note for the user about deleting and the Received percentage. --%>
    <p class="hint mt-3">Only draft orders can be deleted. Received = accepted ÷ ordered × 100</p>
</asp:Content>
 
