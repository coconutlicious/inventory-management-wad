<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockItemForm.aspx.cs" Inherits="inventory_department.ItemModule___alysa.StockItemForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h1>
        <asp:Literal ID="litTitle" runat="server" Text="Add stock item" /></h1>
    <p class="text-secondary">Module 1 by Alysa</p>
    <asp:ValidationSummary ID="vsItem" runat="server" HeaderText="Please fix the following:" CssClass="alert alert-danger" />

    <div class="row g-4 align-items-start">
        <div class="col-xl-7">
            <asp:Panel ID="pnlForm" runat="server" CssClass="card p-4" DefaultButton="btnSave">
                <div class="row g-3">
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtCode" CssClass="form-label">Item code</asp:Label>
                        <asp:TextBox ID="txtCode" runat="server" CssClass="form-control" ReadOnly="true" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtName" CssClass="form-label">Item name</asp:Label>
                        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ErrorMessage="Item name is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revName" runat="server" ControlToValidate="txtName" ValidationExpression="^[A-Za-z0-9][A-Za-z0-9 .,'()&/\-]{2,99}$" ErrorMessage="Item name needs at least 3 letters or numbers." Text="At least 3 letters or numbers" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlCategory" CssClass="form-label">Category</asp:Label>
                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select">
                            <asp:ListItem Value="" Text="-- Select a category --" />
                            <asp:ListItem>Furniture</asp:ListItem>
                            <asp:ListItem>Stationery</asp:ListItem>
                            <asp:ListItem>Catering</asp:ListItem>
                            <asp:ListItem>Equipment</asp:ListItem>
                            <asp:ListItem>Sports</asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="ddlCategory" ErrorMessage="Select a category." Text="Required" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlUnit" CssClass="form-label">Unit</asp:Label>
                        <asp:DropDownList ID="ddlUnit" runat="server" CssClass="form-select">
                            <asp:ListItem Value="" Text="-- Select a unit --" />
                            <asp:ListItem>Piece</asp:ListItem>
                            <asp:ListItem>Ream</asp:ListItem>
                            <asp:ListItem>Carton</asp:ListItem>
                            <asp:ListItem>Box</asp:ListItem>
                            <asp:ListItem>Tube</asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvUnit" runat="server" ControlToValidate="ddlUnit" ErrorMessage="Select a unit." Text="Required" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtCost" CssClass="form-label">Unit cost (RM)</asp:Label>
                        <asp:TextBox ID="txtCost" runat="server" CssClass="form-control" TextMode="Number" step="0.01" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvCost" runat="server" ControlToValidate="txtCost" ErrorMessage="Unit cost is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvCost" runat="server" ControlToValidate="txtCost" Type="Double" MinimumValue="0.01" MaximumValue="99999" ErrorMessage="Unit cost must be from 0.01 to 99999." Text="0.01 to 99999" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtOpening" CssClass="form-label">Opening quantity</asp:Label>
                        <asp:TextBox ID="txtOpening" runat="server" CssClass="form-control" TextMode="Number" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvOpening" runat="server" ControlToValidate="txtOpening" ErrorMessage="Opening quantity is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvOpening" runat="server" ControlToValidate="txtOpening" Type="Integer" MinimumValue="0" MaximumValue="100000" ErrorMessage="Opening quantity must be a whole number from 0 to 100000." Text="Whole number, 0 to 100000" CssClass="error" Display="Dynamic" />
                        <asp:CustomValidator ID="cvOpening" runat="server" ControlToValidate="txtOpening" OnServerValidate="cvOpening_ServerValidate" ErrorMessage="Opening quantity is too low for the stock already issued." Text="Too low for the stock already issued" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtReorder" CssClass="form-label">Reorder level</asp:Label>
                        <asp:TextBox ID="txtReorder" runat="server" CssClass="form-control" TextMode="Number" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvReorder" runat="server" ControlToValidate="txtReorder" ErrorMessage="Reorder level is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvReorder" runat="server" ControlToValidate="txtReorder" Type="Integer" MinimumValue="1" MaximumValue="100000" ErrorMessage="Reorder level must be a whole number from 1 to 100000." Text="Whole number, 1 to 100000" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlRecordStatus" CssClass="form-label">Record status</asp:Label>
                        <asp:DropDownList ID="ddlRecordStatus" runat="server" CssClass="form-select">
                            <asp:ListItem>Active</asp:ListItem>
                            <asp:ListItem>Inactive</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-12">
                        <asp:Button ID="btnSave" runat="server" Text="Save item" CssClass="btn btn-stok" OnClick="btnSave_Click" />
                        <a class="btn btn-plain ms-2" href="StockItems.aspx">Back to list</a>
                    </div>
                </div>
            </asp:Panel>
        </div>

        <%-- Calculation. Only this panel refreshes when a number changes. --%>
        <div class="col-xl-5">
            <asp:UpdatePanel ID="upCalc" runat="server" UpdateMode="Conditional">
                <contenttemplate>
                    <div class="calc">
                        <h2>Stock balance</h2>
                        <p>Opening + accepted receipts − issues</p>
                        <div class="line"><span>Opening quantity</span><asp:Label ID="lblOpening" runat="server" /></div>
                        <div class="line"><span>Accepted receipts</span><asp:Label ID="lblReceived" runat="server" /></div>
                        <div class="line"><span>Issues</span><asp:Label ID="lblIssued" runat="server" /></div>
                        <div class="line total"><span>Balance</span><asp:Label ID="lblBalance" runat="server" /></div>
                        <div class="line"><span>Stock value<small>Balance × unit cost</small></span><asp:Label ID="lblValue" runat="server" /></div>
                        <div class="line"><span>Share of reorder level<small>Balance ÷ reorder level × 100</small></span><asp:Label ID="lblShare" runat="server" /></div>
                        <div class="line mb-0"><span>Stock status</span><asp:Label ID="lblStatus" runat="server" /></div>
                    </div>
                </contenttemplate>
                <triggers>
                    <asp:AsyncPostBackTrigger ControlID="txtCost" EventName="TextChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtOpening" EventName="TextChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtReorder" EventName="TextChanged" />
                </triggers>
            </asp:UpdatePanel>
        </div>
    </div>
</asp:Content>
