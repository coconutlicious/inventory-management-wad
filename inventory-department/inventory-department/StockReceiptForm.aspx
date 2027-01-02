<%@ Page Title="Stock Receipts | STOk Mart" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockReceipts.aspx.cs" Inherits="InventorySystem.StockReceipts" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-3">
        <div>
            <h1>Stock Receipts</h1>
            <span class="text-secondary">Module 2 by [MEMBER NAME]</span>
        </div>
        <a class="btn btn-stok" href="StockReceiptForm.aspx">Receive stock</a>
    </div>

    <%-- Search and filters --%>
    <asp:Panel ID="pnlFilter" runat="server" CssClass="row g-3 align-items-end mb-3" DefaultButton="btnApply">
        <div class="col-md-5">
            <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="form-label">Search</asp:Label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Receipt, order or item" />
        </div>
        <div class="col-md-3">
            <asp:Label runat="server" AssociatedControlID="txtFrom" CssClass="form-label">Received from</asp:Label>
            <asp:TextBox ID="txtFrom" runat="server" CssClass="form-control" TextMode="Date" />
        </div>
        <div class="col-md-3">
            <asp:Label runat="server" AssociatedControlID="txtTo" CssClass="form-label">Received to</asp:Label>
            <asp:TextBox ID="txtTo" runat="server" CssClass="form-control" TextMode="Date" />
        </div>
        <div class="col-md-1">
            <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="btn btn-plain w-100" OnClick="btnApply_Click" />
        </div>
        <div class="col-12 mt-0">
            <asp:CompareValidator ID="cvDates" runat="server" ControlToValidate="txtTo" ControlToCompare="txtFrom" Operator="GreaterThanEqual" Type="Date" ErrorMessage="The second date cannot be before the first date." CssClass="error" Display="Dynamic" />
        </div>
    </asp:Panel>

    <%-- List of receipts. Click a column heading to sort. --%>
    <div class="card table-responsive">
        <asp:GridView ID="gvReceipts" runat="server" CssClass="table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="ReceiptID"
            AllowSorting="True" OnSorting="gvReceipts_Sorting" AllowPaging="True" PageSize="10" OnPageIndexChanging="gvReceipts_PageIndexChanging"
            ShowFooter="True" EmptyDataText="No receipts found." OnRowDeleting="gvReceipts_RowDeleting">
            <FooterStyle CssClass="foot" />
            <PagerStyle CssClass="pager" />
            <Columns>
                <asp:BoundField DataField="ReceiptNo" HeaderText="Receipt" SortExpression="ReceiptNo" />
                <asp:BoundField DataField="OrderNo" HeaderText="Order" SortExpression="OrderNo" />
                <asp:BoundField DataField="ItemName" HeaderText="Item" SortExpression="ItemName" />
                <asp:BoundField DataField="ReceiptDate" HeaderText="Date" SortExpression="ReceiptDate" DataFormatString="{0:d MMM yyyy}" />
                <asp:BoundField DataField="QuantityReceived" HeaderText="Received" SortExpression="QuantityReceived" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:BoundField DataField="QuantityDamaged" HeaderText="Damaged" SortExpression="QuantityDamaged" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:BoundField DataField="Accepted" HeaderText="Accepted" SortExpression="Accepted" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:BoundField DataField="AcceptRate" HeaderText="Rate" SortExpression="AcceptRate" DataFormatString="{0:0.0}%" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:BoundField DataField="Cost" HeaderText="Cost (RM)" SortExpression="Cost" DataFormatString="{0:N2}" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <a class="link-edit" href='StockReceiptForm.aspx?id=<%# Eval("ReceiptID") %>'>Edit</a>
                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CssClass="link-delete" CausesValidation="false"
                            OnClientClick="return confirm('Delete this receipt? The accepted quantity will be taken out of stock.');">Delete</asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
    <p class="hint mt-3">Rate = accepted ÷ received × 100</p>
</asp:Content>
