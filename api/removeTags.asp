<!-- #include file="../includes/config.asp" -->
<%
' Set the content type to JSON
Response.ContentType = "application/json"

' Allow cross-origin requests (if needed)
Response.AddHeader "Access-Control-Allow-Origin", "*"

' Retrieve query parameters from the request
Dim docId, tags, authorizationHeader
docId = Request.Form("docid")
tags = Request.Form("tags")
taglist = Split(tags, ",")
authorizationHeader = Request.Form("authorizationHeader")


' Simulate a response based on the query
Dim jsonResponse
If docId <> "" And tags <> "" Then
    ' Define the Confluence API endpoint and parameters
    Dim apiUrl, http, responseText

    For Each tag In taglist
        ' Construct the API URL with query parameters - correct endpoint for removing labels
        apiUrl = CONFLUENCE_BASE_URL & "/rest/api/content/" & Server.URLEncode(docId) & "/label/" & Server.URLEncode(Trim(tag))

        ' Create an HTTP object to make the request
        Set httpRequest = Server.CreateObject("MSXML2.ServerXMLHTTP")
        httpRequest.Open "DELETE", apiUrl, False
        httpRequest.setRequestHeader "Authorization", "Basic " & authorizationHeader
        httpRequest.setRequestHeader "Content-Type", "application/json; charset=UTF-8"
        httpRequest.setRequestHeader "Accept", "application/json"

        ' Send the request and capture the response
        On Error Resume Next
        httpRequest.Send
        If Err.Number = 0 Then
            responseText = httpRequest.responseText
            ' Clean up
            Set httpRequest = Nothing
        Else
            responseText = "{""status"":""error"",""message"":""Failed to remove tag from Confluence""}"
        End If
        On Error GoTo 0
    Next
    
    ' Return success response after processing all tags
    Response.Write "{""status"":""success"",""message"":""Tags removed successfully""}"
    Response.End
Else
    jsonResponse = "{""status"":""error"",""message"":""No query provided""}"

    Response.Write jsonResponse
    Response.End
End If
%>