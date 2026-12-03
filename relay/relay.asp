<%@ Language="VBScript" CodePage="65001" %>
<%
' ─────────────────────────────────────────────────────────────
' 경륜 도구 중계 페이지 (cafe24 등 국내 웹호스팅에 올려서 사용)
' 해외 접속을 막는 사이트(창원 lepopark)를 국내 서버에서 대신 받아 돌려줍니다.
' 1) 아래 RELAY_KEY 를 아무도 모르는 긴 문자열로 바꾸세요.
'    Streamlit Secrets 의 [relay] key 와 똑같아야 합니다.
' 2) 웹 루트(예: /www/relay.asp)에 올리세요.
' ─────────────────────────────────────────────────────────────
Const RELAY_KEY = "changwon-entrants-relay"
Dim ALLOWED : ALLOWED = Array("https://www.lepopark.or.kr/")   ' 이 주소로 시작하는 요청만 중계

Response.Buffer = True

If RELAY_KEY = "여기에-긴-비밀값-입력" Or Request.ServerVariables("HTTP_X_RELAY_KEY") <> RELAY_KEY Then
    Response.Status = "403 Forbidden" : Response.Write "forbidden" : Response.End
End If

Dim target, method, body, ok, p
target = Request.Form("u") : method = UCase(Request.Form("m")) : body = Request.Form("b")
If method <> "POST" Then method = "GET"
ok = False
For Each p In ALLOWED
    If Left(target, Len(p)) = p Then ok = True
Next
If Not ok Then
    Response.Status = "400 Bad Request" : Response.Write "url not allowed" : Response.End
End If

Dim x
Set x = Server.CreateObject("MSXML2.ServerXMLHTTP.6.0")
x.setTimeouts 10000, 10000, 30000, 30000
On Error Resume Next
x.open method, target, False
x.setRequestHeader "User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"
x.setRequestHeader "Accept-Language", "ko-KR,ko;q=0.9"
x.setRequestHeader "Referer", "https://www.lepopark.or.kr/"
If method = "POST" Then
    x.setRequestHeader "Content-Type", "application/x-www-form-urlencoded"
    x.send body
Else
    x.send
End If
If Err.Number <> 0 Then
    Response.Status = "502 Bad Gateway"
    Response.Write "relay error: " & Err.Description
    Response.End
End If
On Error GoTo 0

Response.Status = x.status & " " & x.statusText
Dim ct : ct = x.getResponseHeader("Content-Type")
If ct <> "" Then Response.ContentType = ct
Response.BinaryWrite x.responseBody
Set x = Nothing
%>
