class gbxMutatorList extends gbxDisplayList;

struct MutatorInfo
{
	var string		Name;
    var string		FriendlyName;
    var string      Class;
    var string      Metaclass;
    var string      Description;
    var bool        IsActive;
};

var config array<MutatorInfo>  MutatorList;
var bool bAlreadyLoaded;

static function bool IsIndexValid(int index)
{
	return (index < default.MutatorList.Length) && (index >= 0);
}

static function int GetMutatorListSize()
{
    return( default.MutatorList.Length );
}

static function string GetMutatorName(int index)
{
	return default.MutatorList[index].Name;
}

static function string GetMutatorFriendlyName(int index)
{
	return default.MutatorList[index].FriendlyName;
}

static function string GetMutatorDescription(int index)
{
	return default.MutatorList[index].Description;
}

static function string GetActiveMutatorListString()
{
    local int i;
    local int b;
    local string s;
    s = "";
    b = 1;
    for( i = 0 ;i < default.MutatorList.Length;i++)
    {
        if( default.MutatorList[i].IsActive == true )
        {
            if( b >= 2 ) // rss: anything after the first mutator needs a , infront of it
                s = s $"," $default.MutatorList[i].Name;
            else
                s = "?Mutator=" $default.MutatorList[i].Name;
            b++;
        }
    }
   return s;
}

static function GetMutatorList()
{
   if( !default.bAlreadyLoaded )
   {
       ScanForContent();
       default.bAlreadyLoaded = true;
   }
}

static function bool GetIsActive(int index)
{
   return default.MutatorList[index].IsActive;
}

static function Activate(int index)
{
   default.MutatorList[index].IsActive = true;
}

static function Deactivate(int index)
{
   default.MutatorList[index].IsActive = false;
}

static function SetAllDeactive()
{
	local int i;
	
	for( i=0; i < default.MutatorList.Length; i++)
		default.MutatorList[i].IsActive = false;
}

static function MutatorInfo GetMutatorByIndex(int index)
{
   return default.MutatorList[index];
}

static function int GetIndexByName(string mutName)
{
    local int i;

    for( i=0; i < default.MutatorList.Length; i++)
    {
        if( default.MutatorList[i].Name ~= mutName  || default.MutatorList[i].FriendlyName ~= mutName)
            return i;
    }
    return -1;
}

static function InsertMutator(MutatorInfo newInfo)
{
	local int i;
    for(i = 0; i < default.MutatorList.Length; i++)
    {
          if(default.MutatorList[i].Metaclass ~= newInfo.MetaClass)
          {
               break;
          }
    }
	default.MutatorList.Insert(i, 1);
	default.MutatorList[i] = newInfo;
}

event ParseContentFileInfoLine(string key, string line, string fileName)
{
	local MutatorInfo newInfo;
	local string s;
	local int pos;

	if (!(key ~= "Mutator"))
		return;

    if( !Parse( line, "Class=", newInfo.Class) )
        return;

	Parse( line, "MetaClass=", newInfo.Metaclass);
    Parse( line, "Name=", newInfo.Name);
	Parse( line, "Description=", newInfo.Description);

	newInfo.IsActive = false;

	pos = InStr(newInfo.Name,".");
    s = Right( newInfo.Name,  Len(newInfo.Name) - pos - 1 );
    newInfo.FriendlyName = s;

	InsertMutator(newInfo);
}

defaultproperties
{
    bAlreadyLoaded = false;
}
