<!-- #include file="../includes/config.asp" -->
<%
' Set the content type to JSON
Response.ContentType = "application/json"

' Allow cross-origin requests (if needed)
Response.AddHeader "Access-Control-Allow-Origin", "*"

' Retrieve query parameters from the request
Dim docId, authorizationHeader
docId = Request.Form("docid")
authorizationHeader = Request.Form("authorizationHeader")

' Simulate a response based on the query
Dim jsonResponse
If docId <> "" Then
    ' Define the Confluence API endpoint and parameters
    Dim apiUrl, http, responseText

    ' Construct the API URL with query parameters
    apiUrl = CONFLUENCE_BASE_URL & "/rest/api/content/" & Server.URLEncode(docId) & "/label"

    ' Create an HTTP object to make the request
    Set httpRequest = Server.CreateObject("MSXML2.ServerXMLHTTP")
    httpRequest.Open "GET", apiUrl, False
    httpRequest.setRequestHeader "Authorization", "Basic " & authorizationHeader
    httpRequest.setRequestHeader "Content-Type", "application/json; charset=UTF-8"
    httpRequest.setRequestHeader "Accept", "application/json"

    ' Send the request and capture the response
    On Error Resume Next
    httpRequest.Send
    If Err.Number = 0 Then
        responseText = httpRequest.responseText

        jsonResponse = responseText

        ' Clean up
        Set httpRequest = Nothing

        Response.Write jsonResponse
        Response.End
    Else
        responseText = "{""status"":""error"",""message"":""Failed to fetch data from Confluence""}"
    End If
    On Error GoTo 0
Else
    jsonResponse = "{""status"":""error"",""message"":""No document ID provided""}"

    Response.Write jsonResponse
    Response.End
End If
%>