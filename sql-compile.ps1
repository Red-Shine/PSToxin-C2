$sql = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

//modified version of https://github.com/quasar/Quasar/blob/master/Quasar.Client/Recovery/Utilities/SQLiteHandler.cs

public class SQLiteHandler
{
	private byte[] db_bytes;
	private Encoding encoding;
	private List<string> field_names = new List<string>();
	private List<sqlite_master_entry> master_table_entries = new List<sqlite_master_entry>();
	private ushort page_size;
	private byte[] SQLDataTypeSize = new byte[] { 0, 1, 2, 3, 4, 6, 8, 8, 0, 0 };
	private List<table_entry> table_entries = new List<table_entry>();

	public SQLiteHandler(string baseName)
	{
		if (File.Exists(baseName))
		{
			this.db_bytes = File.ReadAllBytes(baseName);
			if (Encoding.Default.GetString(this.db_bytes, 0, 15) != "SQLite format 3")
			{
				throw new Exception("Not a valid SQLite 3 Database File");
			}
			if (this.db_bytes[52] != 0)
			{
				throw new Exception("Auto-vacuum capable database is not supported");
			}
			//if (this.ConvertToInteger(44, 4) > 3)
			//{
			//	throw new Exception("No supported Schema layer file-format");
			//}
			this.page_size = (ushort)this.ConvertToInteger(16, 2);
			switch (this.ConvertToInteger(56, 4))
			{
				case 0:
				case 1:
					this.encoding = Encoding.Default;
					break;
				case 2:
					this.encoding = Encoding.Unicode;
					break;
				case 3:
					this.encoding = Encoding.BigEndianUnicode;
					break;
				default:
					throw new Exception("Database contains an unsupported encoding, this could also indicate the database is corrupted");
			}

			this.ReadMasterTable(100L);
		}
	}

	private ulong ConvertToInteger(int startIndex, int Size)
	{
		if (Size > 8 || Size == 0)
		{
			return 0;
		}
		ulong num2 = 0;
		for (int i = 0; i < Size; i++)
		{
			num2 = (num2 << 8) | this.db_bytes[startIndex + i];
		}
		return num2;
	}

	private long CVL(int startIndex, int endIndex)
	{
		int num = endIndex - startIndex;
		if (num < 0 || num > 8)
		{
			return 0;
		}
		long num2 = 0;
		for (int i = startIndex; i < endIndex; i++)
		{
			byte num3 = this.db_bytes[i];
			num2 = (num2 << 7) | (uint)(num3 & 0x7F);
		}
		if (num == 8)
		{
			num2 = (num2 << 8) | this.db_bytes[endIndex];
		}
		return num2;
	}

	public int GetRowCount()
	{
		return this.table_entries.Count;
	}

	public string[] GetTableNames()
	{
		List<string> list = new List<string>();
		for (int i = 0; i < this.master_table_entries.Count; i++)
		{
			if (this.master_table_entries[i].item_type == "table")
			{
				list.Add(this.master_table_entries[i].item_name);
			}
		}
		return list.ToArray();
	}

	public string GetValue(int row_num, int field)
	{
		if (row_num >= this.table_entries.Count || field >= this.table_entries[row_num].content.Length)
		{
			return null;
		}
		return this.table_entries[row_num].content[field];
	}

	public string GetValue(int row_num, string field)
	{
		for (int i = 0; i < this.field_names.Count; i++)
		{
			if (this.field_names[i].Equals(field, StringComparison.OrdinalIgnoreCase))
			{
				return this.GetValue(row_num, i);
			}
		}
		return null;
	}

	private int GVL(int startIndex)
	{
		if (startIndex > this.db_bytes.Length)
		{
			return 0;
		}
		for (int i = startIndex; i <= startIndex + 8; i++)
		{
			if (i >= this.db_bytes.Length)
			{
				return 0;
			}
			if ((this.db_bytes[i] & 0x80) == 0)
			{
				return i;
			}
		}
		return (startIndex + 8);
	}

	private void ReadMasterTable(ulong Offset)
	{
		if (this.db_bytes[(int)Offset] == 13)
		{
			int num = Convert.ToUInt16(this.ConvertToInteger((int)Offset + 3, 2));
			for (int i = 0; i < num; i++)
			{
				sqlite_master_entry master_table_entry = new sqlite_master_entry();
				ulong num2 = this.ConvertToInteger((int)Offset + 8 + (i * 2), 2);
				if (Offset != 100)
				{
					num2 += Offset;
				}
				int num3 = this.GVL((int)num2);
				long num4 = this.CVL((int)num2, num3);
				int num5 = this.GVL(num3 + 1);
				master_table_entry.row_id = this.CVL(num3 + 1, num5);
				num2 = Convert.ToUInt64(num5 + 1);
				num3 = this.GVL((int)num2);
				num5 = num3;
				long num6 = this.CVL((int)num2, num3);
				long[] array = new long[5];
				for (int j = 0; j < 5; j++) {
					num3 = num5 + 1;
					num5 = this.GVL(num3);
					num4 = this.CVL(num3, num5);
					if (num4 > 9L)
					{
						array[j] = (num4 - (num4 & 1) - 12) / 2;
					}
					else
					{
						array[j] = this.SQLDataTypeSize[(int)num4];
					}
				}
				master_table_entry.item_type = this.encoding.GetString(this.db_bytes, Convert.ToInt32((long)num2 + num6), (int)array[0]);
				master_table_entry.item_name = this.encoding.GetString(this.db_bytes, Convert.ToInt32((long)num2 + num6 + array[0]), (int)array[1]);
				master_table_entry.root_num = (long)this.ConvertToInteger(Convert.ToInt32((long)num2 + num6 + array[0] + array[1] + array[2]), (int)array[3]);
				master_table_entry.sql_statement = this.encoding.GetString(this.db_bytes, Convert.ToInt32((long)num2 + num6 + array[0] + array[1] + array[2] + array[3]), (int)array[4]);
				this.master_table_entries.Add(master_table_entry);
			}
		}
		else if (this.db_bytes[(int)Offset] == 5)
		{
			int num7 = Convert.ToUInt16(this.ConvertToInteger((int)Offset + 3, 2));
			for (int j = 0; j < num7; j++)
			{
				ushort startIndex = (ushort)this.ConvertToInteger((int)Offset + 12 + (j * 2), 2);
				if (Offset != 100)
				{
					startIndex += (ushort)Offset;
				}
				this.ReadMasterTable(Convert.ToUInt64((this.ConvertToInteger(startIndex, 4) - 1) * this.page_size));
			}
			this.ReadMasterTable(Convert.ToUInt64((this.ConvertToInteger(Convert.ToInt32(Offset + 8), 4) - 1) * this.page_size));
		}
	}

	public bool ReadTable(string TableName)
	{
		int num = -1;
		for (int i = 0; i < this.master_table_entries.Count; i++)
		{
			if (this.master_table_entries[i].item_name.Equals(TableName, StringComparison.OrdinalIgnoreCase))
			{
				num = i;
				break;
			}
		}
		if (num == -1)
		{
			return false;
		}
		string[] array = this.master_table_entries[num].sql_statement.Substring(this.master_table_entries[num].sql_statement.IndexOf("(") + 1).Split(',');
		for (int j = 0; j < array.Length; j++)
		{
			array[j] = array[j].TrimStart();
			int num2 = array[j].IndexOf(" ");
			if (num2 > 0)
			{
				array[j] = array[j].Substring(0, num2);
			}
			if (array[j].StartsWith("UNIQUE", StringComparison.Ordinal))
			{
				break;
			}
			this.field_names.Add(array[j]);
		}
		return this.ReadTableFromOffset((ulong)((this.master_table_entries[num].root_num - 1L) * this.page_size));
	}

	private bool ReadTableFromOffset(ulong Offset)
	{
		if (this.db_bytes[(int)Offset] == 13)
		{
			int num = Convert.ToInt16(this.ConvertToInteger((int)Offset + 3, 2));
			for (int i = 0; i < num; i++)
			{
				table_entry table_entry = new table_entry();
				List<record_header_field> list =  new List<record_header_field>();
				ulong num2 = this.ConvertToInteger((int)Offset + 8 + (i * 2), 2);
				if (Offset != 100)
				{
					num2 += Offset;
				}
				int num3 = this.GVL((int)num2);
				int num4 = this.GVL(num3 + 1);
				table_entry.row_id = this.CVL(num3 + 1, num4);
				num2 = Convert.ToUInt64(num4 + 1);
				num3 = this.GVL((int)num2);
				num4 = num3;
				long num5 = this.CVL((int)num2, num3);
				for (int j = (int)num2 - num3 + 1; j < (int)num5; j += num4 - num3 + 1)
				{
					record_header_field _field = new record_header_field();
					num3 = num4 + 1;
					num4 = this.GVL(num3);
					_field.type = this.CVL(num3, num4);
					if (_field.type > 9L)
					{
						_field.size = (_field.type - (_field.type & 1) - 12) / 2;
					}
					else
					{
						_field.size = this.SQLDataTypeSize[(int)_field.type];
					}
					list.Add(_field);
				}
				table_entry.content = new string[list.Count];
				int num6 = 0;
				for (int k = 0; k < list.Count; k++)
				{
					if (list[k].type > 9L)
					{
						Encoding encoding = list[k].type % 2 == 0 ? this.encoding : Encoding.Default;
						table_entry.content[k] = encoding.GetString(this.db_bytes, (int)num2 + (int)num5 + num6, (int)list[k].size);
					}
					else
					{
						table_entry.content[k] = this.ConvertToInteger((int)num2 + (int)num5 + num6, (int)list[k].size).ToString();
					}
					num6 += (int)list[k].size;
				}
				this.table_entries.Add(table_entry);
			}
		}
		else if (this.db_bytes[(int)Offset] == 5)
		{
			int num7 = Convert.ToUInt16(this.ConvertToInteger((int)Offset + 3, 2));
			for (int m = 0; m < num7; m++)
			{
				ulong num8 = this.ConvertToInteger((int)Offset + 12 + (m * 2), 2) + Offset;
				this.ReadTableFromOffset(Convert.ToUInt64((this.ConvertToInteger((int)num8, 4) - 1) * this.page_size));
			}
			this.ReadTableFromOffset(Convert.ToUInt64((this.ConvertToInteger((int)Offset + 8, 4) - 1) * this.page_size));
		}
		return true;
	}

	private struct record_header_field
	{
		public long size;
		public long type;
	}

	private struct sqlite_master_entry
	{
		public long row_id;
		public string item_type;
		public string item_name;
		public string astable_name;
		public long root_num;
		public string sql_statement;
	}

	private struct table_entry
	{
		public long row_id;
		public string[] content;
	}
}
'@
sc 'sql.cs' $sql
[IO.File]::WriteAllBytes("sql.res", @(0,0,0,0,8,0,0,0))
&"$pwd/compiler/csc" -out:$pwd\sql.dll -win32res:sql.res -t:library $pwd\sql.cs -nologo /o /langversion:7.3
ri "sql.cs"
ri "sql.res"