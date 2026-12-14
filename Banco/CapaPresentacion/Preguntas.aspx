<%@ Page Title="Examen · Examen Final" Language="C#" MasterPageFile="~/CapaPresentacion/Site.Master" AutoEventWireup="true" CodeBehind="Preguntas.aspx.cs" Inherits="Banco.CapaPresentacion.Preguntas" %>

<asp:Content ID="Cuerpo" ContentPlaceHolderID="cuerpo" runat="server">
    <div class="exam-form">
        <header class="exam-header">
            <h1>Examen final</h1>
            <p class="exam-subtitle">Lee cada pregunta y selecciona la respuesta correcta.</p>
        </header>

        <section class="question-card">
            <h2 class="section-title">Pregunta</h2>
            <asp:Label ID="lblpregunta" runat="server" Text="Label" CssClass="question-text"></asp:Label>
        </section>

        <section class="answers-card">
            <h2 class="section-title">Respuestas</h2>
            <div class="answers-list">
                <asp:RadioButton ID="RadioButton1" runat="server" GroupName="Respuestas" CssClass="respuesta" />
                <asp:RadioButton ID="RadioButton2" runat="server" GroupName="Respuestas" CssClass="respuesta" />
                <asp:RadioButton ID="RadioButton3" runat="server" GroupName="Respuestas" CssClass="respuesta" />
                <asp:RadioButton ID="RadioButton4" runat="server" GroupName="Respuestas" CssClass="respuesta" />
            </div>
        </section>

        <div class="exam-actions">
            <asp:Button ID="btnAnterior" runat="server" Text="Anterior" OnClick="btnAnterior_Click" CssClass="exam-button exam-button-secondary" />
            <asp:Button ID="btnsiguiente" runat="server" Text="Siguiente" OnClick="btnsiguiente_Click" CssClass="exam-button exam-button-primary" />
        </div>
    </div>
</asp:Content>
