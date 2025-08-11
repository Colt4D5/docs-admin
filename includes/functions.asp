<%
Function Base64Encode(inputString)
    Dim xml, encodedString
    Set xml = CreateObject("MSXML2.DOMDocument")
    Set node = xml.createElement("Base64Data")
    node.dataType = "bin.base64"
    node.nodeTypedValue = Stream_StringToBinary(inputString)
    encodedString = node.text
    Set xml = Nothing
    Set node = Nothing
    Base64Encode = encodedString
End Function

Function Stream_StringToBinary(inputString)
    Dim stream
    Set stream = CreateObject("ADODB.Stream")
    stream.Type = 2 ' Text
    stream.Charset = "utf-8"
    stream.Open
    stream.WriteText inputString
    stream.Position = 0
    stream.Type = 1 ' Binary
    Stream_StringToBinary = stream.Read
    stream.Close
    Set stream = Nothing
End Function
%>