<%@ Page Title="Stock Receipt | STOk Mart" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockReceiptForm.aspx.cs" Inherits="InventorySystem.StockReceiptForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h1>
        <asp:Literal ID="litTitle" runat="server" Text="Receive stock" /></h1>
    <p class="text-secondary">Module 2 by [MEMBER NAME]</p>
    <asp:ValidationSummary ID="vsReceipt" runat="server" HeaderText="Please fix the following:" CssClass="alert alert-danger" />

    <div class="row g-4 align-items-start">
        <div class="col-xl-7">
            <asp:Panel ID="pnlForm" runat="server" CssClass="card p-4" DefaultButton="btnSave">
                <div class="row g-3">
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtNumber" CssClass="form-label">Receipt number</asp:Label>
                        <asp:TextBox ID="txtNumber" runat="server" CssClass="form-control" ReadOnly="true" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlOrder" CssClass="form-label">Purchase order</asp:Label>
                        <asp:DropDownList ID="ddlOrder" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvOrder" runat="server" ControlToValidate="ddlOrder" ErrorMessage="Select a purchase order." Text="Required" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtDate" CssClass="form-label">Date received</asp:Label>
                        <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="txtDate" ErrorMessage="Date received is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:CustomValidator ID="cvDate" runat="server" ControlToValidate="txtDate" OnServerValidate="cvDate_ServerValidate" ErrorMessage="Date received must be from the order date up to today." Text="From the order date up to today" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtNote" CssClass="form-label">Delivery note number</asp:Label>
                        <asp:TextBox ID="txtNote" runat="server" CssClass="form-control" MaxLength="8" placeholder="DN-00000" />
                        <asp:RequiredFieldValidator ID="rfvNote" runat="server" ControlToValidate="txtNote" ErrorMessage="Delivery note number is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revNote" runat="server" ControlToValidate="txtNote" ValidationExpression="^DN-\d{5}$" ErrorMessage="Delivery note number must look like DN-20418." Text="Use the format DN-00000" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtReceived" CssClass="form-label">Quantity received</asp:Label>
                        <asp:TextBox ID="txtReceived" runat="server" CssClass="form-control" TextMode="Number" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvReceived" runat="server" ControlToValidate="txtReceived" ErrorMessage="Quantity received is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvReceived" runat="server" ControlToValidate="txtReceived" Type="Integer" MinimumValue="1" MaximumValue="100000" ErrorMessage="Quantity received must be a whole number, 1 or more." Text="Whole number, 1 or more" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtDamaged" CssClass="form-label">Quantity damaged</asp:Label>
                        <asp:TextBox ID="txtDamaged" runat="server" CssClass="form-control" TextMode="Number" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvDamaged" runat="server" ControlToValidate="txtDamaged" ErrorMessage="Quantity damaged is required. Enter 0 if none." Text="Required, enter 0 if none" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvDamaged" runat="server" ControlToValidate="txtDamaged" Type="Integer" MinimumValue="0" MaximumValue="100000" ErrorMessage="Quantity damaged must be a whole number, 0 or more." Text="Whole number, 0 or more" CssClass="error" Display="Dynamic" />
                        <asp:CompareValidator ID="cmpDamaged" runat="server" ControlToValidate="txtDamaged" ControlToCompare="txtReceived" Operator="LessThanEqual" Type="Integer" ErrorMessage="Quantity damaged cannot be more than the quantity received." Text="Cannot be more than received" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtReceivedBy" CssClass="form-label">Received by</asp:Label>
                        <asp:TextBox ID="txtReceivedBy" runat="server" CssClass="form-control" ReadOnly="true" />
                        <span class="hint">Logged-in administrator</span>
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtRemarks" CssClass="form-label">Remarks (optional)</asp:Label>
                        <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control" MaxLength="255" placeholder="e.g. 2 cartons crushed" />
                    </div>
                    <div class="col-12">
                        <asp:Button ID="btnSave" runat="server" Text="Save receipt" CssClass="btn btn-stok" OnClick="btnSave_Click" />
                        <a class="btn btn-plain ms-2" href="StockReceipts.aspx">Back to list</a>
                    </div>
                </div>
            </asp:Panel>
        </div>

        <%-- Calculation. Only this panel refreshes when a number changes. --%>
        <div class="col-xl-5">
            <asp:UpdatePanel ID="upCalc" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="calc">
                        <h2>Acceptance and cost</h2>
                        <p>Accepted = received − damaged</p>
                        <div class="line"><span>Still to receive on this order</span><asp:Label ID="lblRemaining" runat="server" /></div>
                        <div class="line"><span>Received</span><asp:Label ID="lblReceived" runat="server" /></div>
                        <div class="line"><span>Damaged</span><asp:Label ID="lblDamaged" runat="server" /></div>
                        <div class="line total"><span>Accepted</span><asp:Label ID="lblAccepted" runat="server" /></div>
                        <div class="line"><span>Acceptance rate<small>Accepted ÷ received × 100</small></span><asp:Label ID="lblRate" runat="server" /></div>
                        <div class="line"><span>Receipt cost<small>Accepted × order unit price</small></span><asp:Label ID="lblCost" runat="server" /></div>
                        <div class="line mb-0"><span>Order received so far<small>After this receipt</small></span><asp:Label ID="lblProgress" runat="server" /></div>
                    </div>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="ddlOrder" EventName="SelectedIndexChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtReceived" EventName="TextChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtDamaged" EventName="TextChanged" />
                </Triggers>
            </asp:UpdatePanel>
        </div>
    </div>
</asp:Content>
