<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Something went wrong"/>
<%@ include file="header.jsp" %>
<section class="empty-state error-state">
    <p class="eyebrow">LET'S TRY THAT AGAIN</p>
    <h1>We couldn't complete that request.</h1>
    <p><c:out value="${errorMessage}"/></p>
    <a class="button button-dark" href="${pageContext.request.contextPath}/shop">Return to the shop</a>
</section>
<%@ include file="footer.jsp" %>
