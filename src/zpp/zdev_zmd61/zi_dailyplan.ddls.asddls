@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Daily Plan'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_DAILYPLAN
  as select from zdt_dailyplan
  association to parent ZI_PP_ZMD61 as _Head on _Head.Headerid = $projection.Headerid
{
  key headerid            as Headerid,
  key childid             as Childid,
      serialno1           as Serialno1,
      versionactive1      as Versionactive1,
      uom1                as Uom1,
      updatedversion1     as Updatedversion1,
      updatedversiondate1 as Updatedversiondate1,
      month1              as Month1,
      year1               as Year1,
      day1                as Day1,
      day2                as Day2,
      day3                as Day3,
      day4                as Day4,
      day5                as Day5,
      day6                as Day6,
      day7                as Day7,
      day8                as Day8,
      day9                as Day9,
      day10               as Day10,
      day11               as Day11,
      day12               as Day12,
      day13               as Day13,
      day14               as Day14,
      day15               as Day15,
      day16               as Day16,
      day17               as Day17,
      day18               as Day18,
      day19               as Day19,
      day20               as Day20,
      day21               as Day21,
      day22               as Day22,
      day23               as Day23,
      day24               as Day24,
      day25               as Day25,
      day26               as Day26,
      day27               as Day27,
      day28               as Day28,
      day29               as Day29,
      day30               as Day30,
      day31               as Day31,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat      as Lastchangedat,
      _Head
}
