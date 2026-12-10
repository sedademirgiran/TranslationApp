using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DictionaryApi.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class HistoryTranslation : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "Translation",
                table: "SearchHistory",
                type: "nvarchar(200)",
                maxLength: 200,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Translation",
                table: "SearchHistory");
        }
    }
}
