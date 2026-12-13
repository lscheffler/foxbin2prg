*BuildMe.prg for [add your application]
*
* This program should perform any build tasks necessary for the project, such
* as updating version numbers in code or include files. This program can use the public
* variables discussed in the documentation as necessary.
Local;
 lcTemplate   As String,;
 lcMD         As String,;
 lcStartDelim As String,;
 lcEndDelim   As String,;
 lcMD         As String,;
 lcVerno      As String,;
 lnProject    As Integer,;
 lnStart      As Integer,;
 lnEnd        As Integer,;
 lnLen        As Integer,;
 llFound      As Boolean,;
 loProject    As Project

*Get FoxBin2Prg verno from FoxBin2Prg.prg
lcVerno = "VERNO"
Do foxbin2prg.prg With lcVerno

*Set Thor verno
pcVersion = m.lcVerno
pcFullVersion = m.lcVerno
pcPJXFile = pcPJXFile	&&"foxbin2prg.pjx"
*Set FoxBin2Prg.exe verno
For lnProject = 1 To _vfp.Projects.Count
 If Upper(Fullpath(m.pcPJXFile))==Upper(_vfp.Projects(m.lnProject).Name) Then
  _vfp.Projects(m.lnProject).VersionNumber = m.lcVerno
  llFound = .T.
  Exit

 Endif &&Upper(Fullpath(m.pcPJXFile))==Upper(_vfp.Projects(m.lnProject).Name)
Endfor &&lnProject

If !m.llFound
 If _vfp.Projects.Count>0
  loProject = _vfp.ActiveProject
 Endif &&_Vfp.Projects.Count>0

 Modify Project (Fullpath(m.pcPJXFile)) Noshow Nowait Noprojecthook
 _vfp.ActiveProject.VersionNumber = m.lcVerno
 _vfp.ActiveProject.Close

 If _vfp.Projects.Count>0
  _vfp.ActiveProject = m.loProject
 Endif &&_Vfp.Projects.Count>0
Endif &&!m.llFound

*set english on
llFound = File(Fullpath("FOXBIN2PRG.CFG"))
If m.llFound
 Rename foxbin2prg.CFG To foxbin2prg.CFG.tmp
Endif &&m.llFound

*export foxbin2prg.cfg.txt and foxbin2prg.dbf.cfg.txt
Strtofile("Language: EN","FOXBIN2PRG.CFG")
Do foxbin2prg.prg With "-c", "foxbin2prg.cfg.txt"
Do foxbin2prg.prg With "-t", "foxbin2prg.dbf.cfg.txt"
Delete File foxbin2prg.CFG

*set english off
If m.llFound
 Rename foxbin2prg.CFG.tmp To foxbin2prg.CFG
Endif &&m.llFound

*alter the settings docu file, change templates to neweset version
If File(Fullpath("docs\FoxBin2Prg_Settings.md.bak")) Then
 Delete File docs\FoxBin2Prg_Settings.Md.bak
Endif &&File(Fullpath("docs\FoxBin2Prg_Settings.md.bak"))
Copy File docs\FoxBin2Prg_Settings.Md To docs\FoxBin2Prg_Settings.Md.bak

lcMD = Filetostr("docs\FoxBin2Prg_Settings.md")
TEXT To lcStartDelim Noshow
<!--START CONFIGEXAMPLE-->
```

ENDTEXT &&lcStartDelim
TEXT To lcEndDelim Noshow
```
<!--END CONFIGEXAMPLE-->
ENDTEXT &&lcEndDelim
lnStart = At(lcStartDelim,lcMD)
lnEnd   = At(lcEndDelim,lcMD)
lnLen   = Len(lcStartDelim)

lcTemplate = Filetostr("foxbin2prg.cfg.txt")
lcMD = Stuff(lcMD, lnStart+lnLen, lnEnd-lnStart-lnLen-2, lcTemplate)


TEXT To lcStartDelim Noshow
<!--START TABLEEXAMPLE-->
```

ENDTEXT &&lcStartDelim
TEXT To lcEndDelim Noshow
```
<!--END TABLEEXAMPLE-->
ENDTEXT &&lcEndDelim

lnStart = At(lcStartDelim,lcMD)
lnEnd   = At(lcEndDelim,lcMD)
lnLen   = Len(lcStartDelim)

lcTemplate = Filetostr("foxbin2prg.dbf.cfg.txt")
lcMD = Stuff(lcMD, lnStart+lnLen, lnEnd-lnStart-lnLen-2, lcTemplate)

Strtofile(lcMD,"docs\FoxBin2Prg_Settings.md")

Return

*Stuff we can do:
* - get version number (pcVersion) from an include file
* - set version number (pcVersion) to an include file
* - set version number to pjx used
* - set debug info off in pjx or include file
* - If FoxBin2Prg internal to VFPXDeployment is not fitting, run own way
* - create pcFullVersion like you use in the .VersionNumber of Version*.txt file for use in README.md
*   (else it will use pcVersion)
*   like the example in the Version text template:
pcFullVersion = pcVersion+' - ' + pcJulian
* - copy files to ../InstalledFiles subfolder
* - modify documentation
